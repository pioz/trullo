namespace :mcp do
  desc "Start the Trullo MCP server (requires TRULLO_API_TOKEN env var)"
  task :server do
    exec RbConfig.ruby, Rails.root.join("mcp/server.rb").to_s
  end
end
