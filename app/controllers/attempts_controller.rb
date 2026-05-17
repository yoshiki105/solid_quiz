class AttemptsController < ApplicationController
  def create
    quiz_session = QuizSession.find(params[:quiz_session_id])
    question = Question.find(params[:question_id])

    if quiz_session.attempts.exists?(order_index: params[:order_index])
      redirect_to question_quiz_session_path(quiz_session, order: params[:order_index]) and return
    end

    attempt = quiz_session.answer!(question, params[:selected_principle])

    redirect_to question_quiz_session_path(
      quiz_session,
      order: attempt.order_index,
      answered: true
    )
  end
end
