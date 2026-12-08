# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include Pagy::Method

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :authenticate_user!
  before_action :find_root_categories
  before_action :active_cart

  rescue_from CanCan::AccessDenied do |_exception|
    redirect_to root_url, alert: t('alert.cancan_access_denied')
  end

  private

  def find_root_categories
    @navbar_root_categories = Category.where(ancestry: nil)
  end

  def active_cart
    return unless user_signed_in?

    @cart ||= Cart.where(user_id: current_user.id, cart_status: 'active')
                  .where('expiration_time > ?', 24.hours.ago).last

    return unless @cart.nil?

    @cart = Cart.create(user_id: current_user.id, cart_status: 'active')
  end

  def avaliable_products_hash
    @avaliable_products = {}
    input = Storehouse.where(operation_type: 'input').group(:product_id).sum(:quantity)
    output = Storehouse.where(operation_type: %w[cart paided sended]).group(:product_id).sum(:quantity)
    input.each_pair do |key, value|
      if output[key].present?
        @avaliable_products[key] = value - output[key] if (value - output[key]).positive?
      else
        @avaliable_products[key] = value
      end
    end
    @sales = Sale.where(start_date: ..Time.zone.today, end_date: Time.zone.today..)
                 .pluck(:product_id, :percentage).to_h
  end
end
