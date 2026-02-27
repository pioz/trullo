module ApplicationHelper
  include LucideRails::RailsHelper

  def icon(name, **options)
    options[:class] = ["inline-block shrink-0", options[:class]].compact.join(" ")
    lucide_icon(name, **options)
  end

  def user_avatar_tag(user, size_class: "w-8 h-8")
    if user.avatar.attached?
      image_tag user.avatar, class: "#{size_class} rounded-full object-cover shrink-0", alt: user.name
    else
      css = "#{size_class} rounded-full bg-latte-surface1 dark:bg-macchiato-surface1 " \
            "flex items-center justify-center shrink-0"
      content_tag :span, class: css do
        icon "user", class: "w-4 h-4"
      end
    end
  end
end
