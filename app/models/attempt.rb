class Attempt < ApplicationRecord
  belongs_to :quiz_session
  belongs_to :question

  validates :selected_principle, presence: true, inclusion: { in: Question::PRINCIPLES }
  validates :order_index, presence: true
end
