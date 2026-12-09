# frozen_string_literal: true

class Storehouse < ApplicationRecord
  belongs_to :product

  has_one :cart_storehouse, dependent: :destroy
  has_one :cart, through: :cart_storehouse, dependent: nil
  has_one :order_item, dependent: nil

  enum :operation_type, { input: 0, cart: 1, paided: 2, sended: 3 }

  validates :operation_type, :quantity, presence: true
  validates :quantity, numericality: { only_integer: true }
end
