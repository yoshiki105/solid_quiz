class HomeController < ApplicationController
  def index
    ids = session[:quiz_session_ids].presence || []
    completed = QuizSession.where(id: ids).where.not(completed_at: nil)
    @best_score  = completed.maximum(:score)  || 0
    @best_streak = completed.maximum(:best_streak) || 0
    @play_count  = completed.count
  end
end
