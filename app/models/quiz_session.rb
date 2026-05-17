class QuizSession < ApplicationRecord
  has_many :attempts, dependent: :destroy
  has_many :questions, through: :attempts

  def completed?
    completed_at.present?
  end

  def ordered_question_ids
    JSON.parse(question_order)
  end

  def build_question_order!
    ids = Question.pluck(:id)
    ordered_ids = ordered? ? ids.sort : ids.shuffle
    update!(question_order: ordered_ids.to_json)
  end

  def answer!(question, selected_principle)
    correct = question.violated_principle == selected_principle
    new_streak = correct ? current_streak + 1 : 0

    attempt = attempts.create!(
      question: question,
      selected_principle: selected_principle,
      is_correct: correct,
      order_index: attempts.count + 1
    )

    update!(
      score: score + (correct ? 1 : 0),
      current_streak: new_streak,
      best_streak: [best_streak, new_streak].max
    )

    update!(completed_at: Time.current) if attempts.reload.count >= total_questions

    attempt
  end
end
