#!/usr/bin/env ruby
# frozen_string_literal: true

# Trullo MCP Server
#
# Implements the Model Context Protocol over stdio so that AI agents can
# interact with a running Trullo instance.
#
# Required environment variables:
#   TRULLO_API_TOKEN  — api_token of the Trullo user that will author API actions
#   TRULLO_BASE_URL   — Base URL of the Trullo app (default: http://localhost:3000)
#
# Usage (Claude Desktop config):
#   {
#     "mcpServers": {
#       "trullo": {
#         "command": "ruby",
#         "args": ["/path/to/trullo/mcp/server.rb"],
#         "env": {
#           "TRULLO_API_TOKEN": "your_secret_token",
#           "TRULLO_BASE_URL": "http://localhost:3000"
#         }
#       }
#     }
#   }

require "json"
require "net/http"
require "uri"

BASE_URL  = ENV.fetch("TRULLO_BASE_URL", "http://localhost:3000")
API_TOKEN = ENV.fetch("TRULLO_API_TOKEN") { abort "TRULLO_API_TOKEN is required" }

# ---------------------------------------------------------------------------
# HTTP helpers
# ---------------------------------------------------------------------------

def api(method, path, body = nil)
  uri  = URI("#{BASE_URL}#{path}")
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = uri.scheme == "https"

  klass = { "GET" => Net::HTTP::Get, "POST" => Net::HTTP::Post }.fetch(method)
  req   = klass.new(uri)
  req["Authorization"] = "Bearer #{API_TOKEN}"
  req["Content-Type"]  = "application/json"
  req["Accept"]        = "application/json"
  req.body = body.to_json if body

  response = http.request(req)
  JSON.parse(response.body)
rescue StandardError => e
  { "error" => e.message }
end

# ---------------------------------------------------------------------------
# Tool definitions
# ---------------------------------------------------------------------------

TOOLS = [
  {
    name: "list_projects",
    description: "List all projects in Trullo.",
    inputSchema: { type: "object", properties: {}, required: [] }
  },
  {
    name: "list_tasks",
    description: "List tasks inside a project.",
    inputSchema: {
      type: "object",
      properties: {
        project_id: { type: "integer", description: "ID of the project" }
      },
      required: ["project_id"]
    }
  },
  {
    name: "create_task",
    description: "Create a new task in a project.",
    inputSchema: {
      type: "object",
      properties: {
        project_id: { type: "integer", description: "ID of the project" },
        title: { type: "string", description: "Task title" },
        description: { type: "string", description: "Optional task description (plain text or HTML)" },
        labels: {
          type: "array",
          items: { type: "string", enum: %w[bug feature performance refactor sentry] },
          description: "Optional labels"
        }
      },
      required: %w[project_id title]
    }
  },
  {
    name: "add_comment",
    description: "Add a comment to a task.",
    inputSchema: {
      type: "object",
      properties: {
        project_id: { type: "integer", description: "ID of the project" },
        task_id: { type: "integer", description: "ID of the task" },
        body: { type: "string", description: "Comment body (plain text or HTML)" }
      },
      required: %w[project_id task_id body]
    }
  }
].freeze

# ---------------------------------------------------------------------------
# Tool execution
# ---------------------------------------------------------------------------

def tool_list_projects
  data = api("GET", "/api/v1/projects")
  return "No projects found." if data.empty?

  data.map do |p|
    "• [#{p['id']}] #{p['name']}#{" — #{p['description']}" unless p['description'].to_s.empty?}"
  end.join("\n")
end

def tool_list_tasks(args)
  data = api("GET", "/api/v1/projects/#{args['project_id']}/tasks")
  return "No tasks found." if data.empty?

  data.map do |t|
    labels = t["labels"]&.any? ? " [#{t['labels'].join(', ')}]" : ""
    "• [#{t['id']}] (#{t['status']})#{labels} #{t['title']}"
  end.join("\n")
end

def tool_create_task(args)
  data = api("POST", "/api/v1/projects/#{args['project_id']}/tasks",
    { task: { title: args["title"], description: args["description"],
              labels: args["labels"] || [] } })
  return "Error: #{data['errors']&.join(', ') || data['error']}" unless data["id"]

  "Task created — ID: #{data['id']}, title: \"#{data['title']}\", status: #{data['status']}"
end

def tool_add_comment(args)
  data = api("POST", "/api/v1/projects/#{args['project_id']}/tasks/#{args['task_id']}/comments",
    { comment: { body: args["body"] } })
  return "Error: #{data['errors']&.join(', ') || data['error']}" unless data["id"]

  "Comment added — ID: #{data['id']}"
end

def call_tool(name, args)
  case name
  when "list_projects" then tool_list_projects
  when "list_tasks"    then tool_list_tasks(args)
  when "create_task"   then tool_create_task(args)
  when "add_comment"   then tool_add_comment(args)
  else "Unknown tool: #{name}"
  end
rescue StandardError => e
  "Error: #{e.message}"
end

# ---------------------------------------------------------------------------
# JSON-RPC / MCP protocol
# ---------------------------------------------------------------------------

def dispatch(method, params)
  case method
  when "initialize"
    { protocolVersion: "2024-11-05", capabilities: { tools: {} },
      serverInfo: { name: "trullo", version: "1.0.0" } }
  when "tools/list"
    { tools: TOOLS }
  when "tools/call"
    text = call_tool(params["name"], params["arguments"] || {})
    { content: [{ type: "text", text: text }] }
  when "ping"
    {}
  else
    raise NotImplementedError, "Method not found"
  end
end

def handle(request)
  id = request["id"]
  return nil if id.nil?

  { jsonrpc: "2.0", id: id, result: dispatch(request["method"], request["params"] || {}) }
rescue NotImplementedError => e
  { jsonrpc: "2.0", id: id, error: { code: -32_601, message: e.message } }
end

# ---------------------------------------------------------------------------
# Main loop
# ---------------------------------------------------------------------------

$stdout.sync = true
$stderr.sync = true

$stdin.each_line do |line|
  line.strip!
  next if line.empty?

  request  = JSON.parse(line)
  response = handle(request)
  $stdout.puts response.to_json if response
rescue JSON::ParserError => e
  warn "JSON parse error: #{e.message}"
rescue StandardError => e
  warn "Unhandled error: #{e.message}"
end
