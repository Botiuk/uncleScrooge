# frozen_string_literal: true

module CategoriesHelper
  def render_left_bar_categories(categories)
    return '' if categories.empty?

    content_tag(:ul, class: 'ps-3 text-sm sm:text-base') do
      categories.map do |category, children|
        content_tag(:li, class: '') do
          link = link_to(category.name, shop_path(id: category.id), class: '')
          sub_menu = children.any? ? render_left_bar_categories(children) : ''.html_safe

          link + sub_menu
        end
      end.join.html_safe
    end
  end
end
