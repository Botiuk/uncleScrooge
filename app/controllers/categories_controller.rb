# frozen_string_literal: true

class CategoriesController < ApplicationController
  skip_before_action :authenticate_user!, only: :shop
  before_action :set_category, only: %i[edit update show destroy shop]
  authorize_resource

  def index
    @categories = Category.includes(avatar_attachment: :blob).where(ancestry: nil).order(:name)
  end

  def show
    @categories = @category.children.with_attached_avatar
  end

  def new
    @category = Category.new(parent_id: params[:parent_id])
  end

  def edit; end

  def create
    @category = Category.new(category_params)
    if @category.save
      redirect_to category_path(@category), notice: t('notice.create.category')
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @category.update(category_params)
      redirect_to category_path(@category), notice: t('notice.update.category')
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @products = Product.where(category_id: @category.id).ids
    parent = @category.parent
    if @category.has_children?
      redirect_to category_path(@category), alert: t('alert.destroy.category')
    elsif @products.present?
      redirect_to shop_path(id: @category.id), alert: t('alert.destroy.category_with_products')
    else
      @category.destroy
      if parent.present?
        redirect_to category_path(parent), notice: t('notice.destroy.category')
      else
        redirect_to categories_path, notice: t('notice.destroy.category')
      end
    end
  end

  def shop
    @pagy, @products = pagy(Product.includes(photos_attachments: :blob).where(category_id: @category.descendant_ids)
                                   .or(Product.includes(photos_attachments: :blob).where(category_id: @category.id))
                                              .order(:price), limit: 20)
    avaliable_products_hash
    @left_bar_categories = @category.root.subtree.arrange(order: :name)
  rescue Pagy::OverflowError
    redirect_to root_path
  end

  private

  def set_category
    @category = Category.find(params.expect(:id))
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def category_params
    params.expect(category: %i[name avatar description parent_id])
  end
end
