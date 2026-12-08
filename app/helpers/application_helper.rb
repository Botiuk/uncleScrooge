# frozen_string_literal: true

module ApplicationHelper
  def nested_ancestry_dropdown(items = nil, depth = 0)
    items.flat_map do |item, sub_items|
      label = "#{'- ' * depth}#{item.name}"
      [[label, item.id]] + nested_ancestry_dropdown(sub_items, depth + 1)
    end
  end
end
