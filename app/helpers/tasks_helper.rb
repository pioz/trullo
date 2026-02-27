module TasksHelper
  LABEL_COLORS = {
    "bug" => "bg-latte-red/15 text-latte-red dark:bg-macchiato-red/15 dark:text-macchiato-red",
    "feature" => "bg-latte-green/15 text-latte-green dark:bg-macchiato-green/15 dark:text-macchiato-green",
    "performance" => "bg-latte-blue/15 text-latte-blue dark:bg-macchiato-blue/15 dark:text-macchiato-blue",
    "refactor" => "bg-latte-teal/15 text-latte-teal dark:bg-macchiato-teal/15 dark:text-macchiato-teal",
    "sentry" => "bg-latte-peach/15 text-latte-peach dark:bg-macchiato-peach/15 dark:text-macchiato-peach"
  }.freeze
end
