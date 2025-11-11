class PhoneNumber < ApplicationRecord
  has_many :call_logs, dependent: :destroy
  validates :number, presence: true, uniqueness: true
end
