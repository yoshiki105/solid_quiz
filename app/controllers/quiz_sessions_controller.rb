class QuizSessionsController < ApplicationController
  before_action :set_quiz_session, only: [:show, :result]

  def create
    ordered = params[:ordered] == "1"
    @quiz_session = QuizSession.create!(ordered: ordered)
    @quiz_session.build_question_order!
    session[:quiz_session_ids] = (session[:quiz_session_ids] || []) + [@quiz_session.id]
    redirect_to question_quiz_session_path(@quiz_session, order: 1)
  end

  def show
    @order = params[:order].to_i

    if @order > @quiz_session.total_questions
      redirect_to result_quiz_session_path(@quiz_session) and return
    end

    question_id = @quiz_session.ordered_question_ids[@order - 1]
    @question = Question.find(question_id)
    @last_attempt = @quiz_session.attempts.find_by(order_index: @order)

    # 完了済みかつこのページに表示すべき回答がない場合のみ結果へ
    if @quiz_session.completed? && @last_attempt.nil?
      redirect_to result_quiz_session_path(@quiz_session) and return
    end
  end

  def result
    redirect_to root_path unless @quiz_session.completed?
    @attempts = @quiz_session.attempts.includes(:question).order(:order_index)
  end

  private

  def set_quiz_session
    @quiz_session = QuizSession.find(params[:id])
  end
end
