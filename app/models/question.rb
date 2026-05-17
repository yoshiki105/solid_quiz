class Question < ApplicationRecord
  PRINCIPLES = %w[
    single_responsibility
    open_closed
    liskov_substitution
    interface_segregation
    dependency_inversion
  ].freeze

  PRINCIPLE_LABELS = {
    "single_responsibility"   => "S: 単一責任の原則",
    "open_closed"             => "O: オープン・クローズドの原則",
    "liskov_substitution"     => "L: リスコフの置換原則",
    "interface_segregation"   => "I: インターフェース分離の原則",
    "dependency_inversion"    => "D: 依存性逆転の原則"
  }.freeze

  PRINCIPLE_DESCRIPTIONS = [
    { letter: "S", value: "single_responsibility", name: "単一責任の原則",
      desc: "クラスが変更される理由はひとつだけであるべき。複数の責務を持つクラスは分割する。" },
    { letter: "O", value: "open_closed",           name: "オープン・クローズドの原則",
      desc: "拡張に対して開かれており、修正に対して閉じている。型チェックや分岐を追加せず、新クラスを追加して拡張する。" },
    { letter: "L", value: "liskov_substitution",   name: "リスコフの置換原則",
      desc: "サブクラスは親クラスの代わりとして機能できるべき。継承先が親の契約（振る舞い）を破ってはならない。" },
    { letter: "I", value: "interface_segregation", name: "インターフェース分離の原則",
      desc: "使わないメソッドへの依存を強制しない。必要なインターフェースのみを公開・要求する。" },
    { letter: "D", value: "dependency_inversion",  name: "依存性逆転の原則",
      desc: "具象クラスに直接依存せず、抽象（インターフェース）に依存する。依存性は外部から注入する。" }
  ].freeze

  has_many :attempts, dependent: :destroy

  validates :title, presence: true
  validates :bad_code, presence: true
  validates :violated_principle, presence: true, inclusion: { in: PRINCIPLES }
  validates :explanation, presence: true

  def principle_label
    PRINCIPLE_LABELS[violated_principle]
  end
end
