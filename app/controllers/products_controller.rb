# frozen_string_literal: true

class ProductsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show search]
  before_action :set_product, only: %i[edit update show]
  before_action :ancestry_formhelper, only: %i[new create edit update]
  authorize_resource

  def index
    @pagy, @products = pagy(Product.includes(photos_attachments: :blob).order(:price), limit: 30)
    avaliable_products_hash
  rescue Pagy::OverflowError
    redirect_to products_path(page: 1)
  end

  def show
    @category = Category.find(@product.category_id)
    @product_avaliable = Storehouse.where(product_id: @product.id).sum(:quantity)
    @storehouse_record = @cart.storehouses.find_by(product_id: @product.id) if user_signed_in?
    @sale = Sale.where(product_id: @product.id).where(end_date: Time.zone.today..).last
  end

  def new
    @product = Product.new(category_id: params[:category_id])
  end

  def edit; end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to product_path(@product), notice: t('notice.create.product')
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @product.update(product_params)
      attachments = ActiveStorage::Attachment.where(id: params[:deleted_photo_ids])
      attachments.map(&:purge)

      redirect_to product_path(@product), notice: t('notice.update.product')
    else
      render :edit, status: :unprocessable_content
    end
  end

  def search
    if params[:product_name].blank?
      redirect_to root_path, alert: t('alert.search.product')
    else
      @pagy, @products = pagy(Product.where('lower(name) LIKE ?', "%#{params.expect(:product_name).downcase}%")
                                     .order(:price), limit: 20)
      @search_param = params[:product_name]
      avaliable_products_hash
    end
  rescue Pagy::OverflowError
    redirect_to root_path
  end

  private

  def ancestry_formhelper
    @categories = Category.arrange(order: :name)
  end

  def set_product
    @product = Product.includes(photos_attachments: :blob).find(params.expect(:id))
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def product_params
    params.expect(product: [:name, :price, :description, :category_id, { photos: [] }])
  end
end
