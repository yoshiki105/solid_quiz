# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_05_17_060647) do
  create_table "attempts", force: :cascade do |t|
    t.integer "quiz_session_id", null: false
    t.integer "question_id", null: false
    t.string "selected_principle"
    t.boolean "is_correct"
    t.integer "order_index"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["question_id"], name: "index_attempts_on_question_id"
    t.index ["quiz_session_id"], name: "index_attempts_on_quiz_session_id"
  end

  create_table "questions", force: :cascade do |t|
    t.string "title"
    t.text "bad_code"
    t.string "violated_principle"
    t.text "explanation"
    t.string "chapter_ref"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "good_code"
  end

  create_table "quiz_sessions", force: :cascade do |t|
    t.integer "score", default: 0, null: false
    t.integer "total_questions", default: 10, null: false
    t.integer "current_streak", default: 0, null: false
    t.integer "best_streak", default: 0, null: false
    t.boolean "ordered", default: false, null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "question_order"
  end

  add_foreign_key "attempts", "questions"
  add_foreign_key "attempts", "quiz_sessions"
end
