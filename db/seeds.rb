Question.destroy_all

questions = [
  {
    title: "GearクラスがWheelの知識を直接持っている",
    chapter_ref: "第2章",
    violated_principle: "single_responsibility",
    bad_code: <<~RUBY,
      class Gear
        attr_reader :chainring, :cog, :rim, :tire

        def initialize(chainring, cog, rim, tire)
          @chainring = chainring
          @cog       = cog
          @rim       = rim
          @tire      = tire
        end

        def ratio
          chainring / cog.to_f
        end

        def gear_inches
          ratio * (rim + (tire * 2))
        end
      end
    RUBY
    good_code: <<~RUBY,
      class Gear
        attr_reader :chainring, :cog, :wheel

        def initialize(chainring:, cog:, wheel:)
          @chainring = chainring
          @cog       = cog
          @wheel     = wheel
        end

        def ratio
          chainring / cog.to_f
        end

        def gear_inches
          ratio * wheel.diameter
        end
      end

      class Wheel
        attr_reader :rim, :tire

        def initialize(rim, tire)
          @rim  = rim
          @tire = tire
        end

        def diameter
          rim + (tire * 2)
        end
      end

      # 使用例
      wheel = Wheel.new(26, 1.5)
      gear  = Gear.new(chainring: 52, cog: 11, wheel: wheel)
      puts gear.gear_inches
    RUBY
    explanation: "Gearクラスはギア比の計算とホイール径の計算という2つの責務を持っています。rim と tire はWheelの知識であり、GearがWheelの構造を直接知るべきではありません。Wheelクラスに切り出すことで各クラスが単一の責務を持てます。"
  },
  {
    title: "型チェックで準備担当者ごとに処理を分岐している",
    chapter_ref: "第6章",
    violated_principle: "open_closed",
    bad_code: <<~RUBY,
      class Trip
        def prepare(preparers)
          preparers.each do |preparer|
            case preparer
            when Mechanic
              preparer.prepare_bicycles(bicycles)
            when TripCoordinator
              preparer.buy_food(customers)
            when Driver
              preparer.gas_up(vehicle)
              preparer.fill_water_tank(vehicle)
            end
          end
        end
      end
    RUBY
    good_code: <<~RUBY,
      # 各Preparerが共通インターフェース prepare_trip(trip) を実装する
      class Mechanic
        def prepare_trip(trip)
          trip.bicycles.each { |b| prepare_bicycle(b) }
        end
      end

      class TripCoordinator
        def prepare_trip(trip)
          buy_food(trip.customers)
        end
      end

      class Driver
        def prepare_trip(trip)
          gas_up(trip.vehicle)
          fill_water_tank(trip.vehicle)
        end
      end

      class Trip
        def prepare(preparers)
          # Tripを変更せず、新しいPreparerを追加できる
          preparers.each { |p| p.prepare_trip(self) }
        end
      end
    RUBY
    explanation: "caseでクラスを判別しているため、新しい種類のPreparerを追加するたびにTripクラスを修正しなければなりません。共通インターフェース（prepare_trip(trip)）を定義することで、Tripを変更せずに拡張できます。"
  },
  {
    title: "RecumbentBikeがBicycleの契約を破っている",
    chapter_ref: "第6章",
    violated_principle: "liskov_substitution",
    bad_code: <<~RUBY,
      class Bicycle
        def spares
          { tire_size: tire_size, chain: chain }
        end
      end

      class RecumbentBike < Bicycle
        def spares
          super.merge(flag: flag)
        end

        def tire_size
          raise NotImplementedError,
            "RecumbentBikeにはtire_sizeがありません"
        end
      end
    RUBY
    good_code: <<~RUBY,
      class Bicycle
        attr_reader :size, :chain, :tire_size

        def initialize(**opts)
          @size      = opts[:size]
          @chain     = opts[:chain]     || default_chain
          @tire_size = opts[:tire_size] || default_tire_size
          post_initialize(opts)
        end

        def spares
          { tire_size: tire_size, chain: chain }.merge(local_spares)
        end

        def default_tire_size
          raise NotImplementedError
        end

        def default_chain; "11-speed"; end
        def local_spares;  {};         end
        def post_initialize(_opts); end
      end

      class RecumbentBike < Bicycle
        attr_reader :flag

        def post_initialize(opts)
          @flag = opts[:flag]
        end

        def local_spares
          { flag: flag }
        end

        # tire_size を必ず実装し、例外を投げない
        def default_tire_size
          "28"
        end
      end
    RUBY
    explanation: "RecumbentBikeはBicycleのサブクラスでありながら、tire_sizeを呼ぶと例外を投げます。親クラスを期待するコードにRecumbentBikeを渡すと壊れるため、リスコフの置換原則に違反しています。サブクラスは親クラスの振る舞いを完全に置き換えられる必要があります。"
  },
  {
    title: "Schedulableモジュールがlead_daysを暗黙的に要求している",
    chapter_ref: "第7章",
    violated_principle: "interface_segregation",
    bad_code: <<~RUBY,
      module Schedulable
        def schedulable?(starting, ending)
          !scheduled?(starting, ending - lead_days)
        end

        def scheduled?(starting, ending)
          schedule.scheduled?(self, starting, ending)
        end

        def schedule
          @schedule ||= ::Schedule.new
        end
        # lead_days は include 先クラスが実装する想定だが明示されていない
      end

      class Vehicle
        include Schedulable
        # lead_days を実装し忘れると schedulable? が NoMethodError
      end
    RUBY
    good_code: <<~RUBY,
      module Schedulable
        def schedulable?(starting, ending)
          !scheduled?(starting, ending - lead_days)
        end

        def scheduled?(starting, ending)
          schedule.scheduled?(self, starting, ending)
        end

        def schedule
          @schedule ||= ::Schedule.new
        end

        # デフォルト実装を提供し、インターフェースを明示する
        def lead_days
          0
        end
      end

      class Bicycle
        include Schedulable

        # 自転車固有のリードタイムで上書き
        def lead_days
          1
        end
      end

      class Vehicle
        include Schedulable

        # 上書きしなければ lead_days = 0 が使われる（クラッシュしない）
      end
    RUBY
    explanation: "Schedulableモジュールはlead_daysの実装をinclude先クラスに強制しますが、それを明示していません。インターフェースが要求するメソッドを明確に定義せず、暗黙の依存を持たせています。明示的にlead_daysをデフォルト実装するか、呼び出し前にrespond_to?で確認する設計が適切です。"
  },
  {
    title: "GearがWheelを直接new()している",
    chapter_ref: "第3章",
    violated_principle: "dependency_inversion",
    bad_code: <<~RUBY,
      class Gear
        attr_reader :chainring, :cog

        def initialize(chainring, cog)
          @chainring = chainring
          @cog       = cog
          @wheel     = Wheel.new(26, 1.5)
        end

        def gear_inches
          ratio * @wheel.diameter
        end

        def ratio
          chainring / cog.to_f
        end
      end
    RUBY
    good_code: <<~RUBY,
      class Gear
        attr_reader :chainring, :cog, :wheel

        # wheelを外から注入し、具象クラスに直接依存しない
        def initialize(chainring:, cog:, wheel:)
          @chainring = chainring
          @cog       = cog
          @wheel     = wheel
        end

        def gear_inches
          ratio * wheel.diameter
        end

        def ratio
          chainring / cog.to_f
        end
      end

      # 本物のWheelでも、diameterを返すどんなオブジェクトでも注入できる
      wheel = Wheel.new(26, 1.5)
      gear  = Gear.new(chainring: 52, cog: 11, wheel: wheel)

      # テスト用スタブも注入可能
      stub_wheel = Struct.new(:diameter).new(29)
      gear2 = Gear.new(chainring: 52, cog: 11, wheel: stub_wheel)
    RUBY
    explanation: "GearがWheel.newを内部で呼び出しているため、Wheelという具象クラスに直接依存しています。wheelを外部から注入（依存性注入）することで、GearはWheelに依存せず、diameterメソッドを持つ任意のオブジェクトを受け取れるようになります。"
  },
  {
    title: "Tripクラスが旅行全体の複数責務を一手に担っている",
    chapter_ref: "第4章",
    violated_principle: "single_responsibility",
    bad_code: <<~RUBY,
      class Trip
        attr_reader :bicycles, :customers, :vehicle

        def prepare(preparers)
          preparers.each { |p| p.prepare_bicycles(bicycles) }
          preparers.each { |p| p.buy_food(customers) }
          preparers.each { |p| p.gas_up(vehicle) }
        end

        def depart
          load_baggage
          notify_customers
          fuel_vehicle
          check_weather
        end

        def cost
          bicycles.sum(&:cost) +
            vehicle.fuel_cost +
            customers.sum(&:food_allowance)
        end
      end
    RUBY
    good_code: <<~RUBY,
      # Trip は旅行のデータ保持だけに専念する
      class Trip
        attr_reader :bicycles, :customers, :vehicle

        def prepare(preparers)
          preparers.each { |p| p.prepare_trip(self) }
        end
      end

      # 出発処理は専用クラスへ
      class TripDeparture
        def depart(trip)
          load_baggage(trip)
          notify_customers(trip)
          fuel_vehicle(trip)
          check_weather(trip)
        end
      end

      # コスト計算も専用クラスへ
      class TripCostCalculator
        def total(trip)
          trip.bicycles.sum(&:cost) +
            trip.vehicle.fuel_cost +
            trip.customers.sum(&:food_allowance)
        end
      end
    RUBY
    explanation: "Tripは旅行の準備調整・出発処理・コスト計算など複数の責務を担っています。各責務を別クラス（TripPreparer, TripDeparture, TripCostCalculator等）に分離することで、単一責任を保ち変更の影響範囲を狭められます。"
  },
  {
    title: "BicycleがスタイルでsparesをIF分岐している",
    chapter_ref: "第6章",
    violated_principle: "open_closed",
    bad_code: <<~RUBY,
      class Bicycle
        attr_reader :style, :size, :tape_color,
                    :front_shock, :rear_shock

        def initialize(**opts)
          @style       = opts[:style]
          @size        = opts[:size]
          @tape_color  = opts[:tape_color]
          @front_shock = opts[:front_shock]
          @rear_shock  = opts[:rear_shock]
        end

        def spares
          if style == :road
            { chain: "11-speed", tire_size: "23",
              tape_color: tape_color }
          elsif style == :mountain
            { chain: "11-speed", tire_size: "2.1",
              front_shock: front_shock }
          end
        end
      end
    RUBY
    good_code: <<~RUBY,
      class Bicycle
        attr_reader :size, :chain, :tire_size

        def initialize(**opts)
          @size      = opts[:size]
          @chain     = opts[:chain]     || default_chain
          @tire_size = opts[:tire_size] || default_tire_size
        end

        def spares
          { chain: chain, tire_size: tire_size }
        end

        def default_chain;     "11-speed"; end
        def default_tire_size; raise NotImplementedError; end
      end

      # 新しい種類を追加してもBicycleを変更しない
      class RoadBike < Bicycle
        attr_reader :tape_color

        def initialize(**opts)
          @tape_color = opts[:tape_color]
          super
        end

        def spares
          super.merge(tape_color: tape_color)
        end

        def default_tire_size; "23"; end
      end

      class MountainBike < Bicycle
        attr_reader :front_shock, :rear_shock

        def initialize(**opts)
          @front_shock = opts[:front_shock]
          @rear_shock  = opts[:rear_shock]
          super
        end

        def spares
          super.merge(front_shock: front_shock)
        end

        def default_tire_size; "2.1"; end
      end
    RUBY
    explanation: "sparesメソッドがstyleの種類に応じてif/elsifで分岐しているため、新しいスタイルを追加するたびにBicycleクラスを変更しなければなりません。継承を使いサブクラス（RoadBike, MountainBike）がsparesを独自に定義することで、親を変更せず拡張できます。"
  },
  {
    title: "Mechanicが自転車の内部構造を直接操作している",
    chapter_ref: "第4章",
    violated_principle: "single_responsibility",
    bad_code: <<~RUBY,
      class Mechanic
        def prepare_trip(trip)
          trip.bicycles.each do |bicycle|
            clean_bicycle(bicycle)
            pump_tires(bicycle)
            lube_chain(bicycle)
            check_brakes(bicycle)
          end
        end

        def clean_bicycle(bike)
          bike.frame.clean
          bike.wheels.each { |w| w.clean }
          bike.drivetrain.clean
        end

        def pump_tires(bike)
          bike.wheels.each do |w|
            w.tire.inflate_to(w.tire.target_pressure)
          end
        end
      end
    RUBY
    good_code: <<~RUBY,
      # Bicycleが自身のメンテナンス方法を知っている
      class Bicycle
        def prepare_for_trip
          clean
          inflate_tires
          lube_chain
          check_brakes
        end

        private

        def clean
          frame.clean
          wheels.each(&:clean)
          drivetrain.clean
        end

        def inflate_tires
          wheels.each { |w| w.tire.inflate_to(w.tire.target_pressure) }
        end
      end

      # MechanicはBicycleの内部構造を知らなくてよい
      class Mechanic
        def prepare_trip(trip)
          trip.bicycles.each(&:prepare_for_trip)
        end
      end
    RUBY
    explanation: "Mechanicはbike.frame、bike.wheels、bike.drivetrainなど自転車の内部構造の知識をすべて持っています。自転車のメンテナンスロジックはBicycle自身が責任を持つべきで、MechanicはBicycle#prepare_for_tripを呼ぶだけにするのが適切です。"
  },
  {
    title: "DiameterRatioがWheelとGear両方の内部詳細に依存している",
    chapter_ref: "第5章",
    violated_principle: "dependency_inversion",
    bad_code: <<~RUBY,
      class DiameterRatio
        def ratio(wheel, gear)
          wheel_diameter = wheel.rim + (wheel.tire * 2)
          gear_ratio     = gear.chainring / gear.cog.to_f
          wheel_diameter / gear_ratio
        end
      end
    RUBY
    good_code: <<~RUBY,
      # WheelとGearが抽象インターフェースを公開する
      class Wheel
        attr_reader :rim, :tire

        def initialize(rim, tire)
          @rim  = rim
          @tire = tire
        end

        def diameter
          rim + (tire * 2)
        end
      end

      class Gear
        attr_reader :chainring, :cog

        def initialize(chainring, cog)
          @chainring = chainring
          @cog       = cog
        end

        def ratio
          chainring / cog.to_f
        end
      end

      # DiameterRatioは抽象（diameter, ratio）にだけ依存する
      class DiameterRatio
        def ratio(wheel, gear)
          wheel.diameter / gear.ratio
        end
      end

      dr    = DiameterRatio.new
      wheel = Wheel.new(26, 1.5)
      gear  = Gear.new(52, 11)
      puts dr.ratio(wheel, gear)
    RUBY
    explanation: "DiameterRatioはwheelのrim/tireフィールドとgearのchainring/cogフィールドに直接アクセスし、内部実装に依存しています。wheel.diameter や gear.ratio という抽象インターフェースに依存することで、具体的な実装が変わっても影響を受けなくなります。"
  },
  {
    title: "StubbedWheelがWheelの置き換えになっていない",
    chapter_ref: "第9章",
    violated_principle: "liskov_substitution",
    bad_code: <<~RUBY,
      class Wheel
        attr_reader :rim, :tire

        def initialize(rim, tire)
          @rim  = rim
          @tire = tire
        end

        def diameter
          rim + (tire * 2)
        end

        def circumference
          diameter * Math::PI
        end
      end

      class StubbedWheel
        attr_reader :rim, :tire

        def initialize(rim, tire)
          @rim  = rim
          @tire = tire
        end

        def diameter
          rim + (tire * 2)
        end
        # circumference が未実装のためWheelの代替として使えない
      end
    RUBY
    good_code: <<~RUBY,
      class Wheel
        attr_reader :rim, :tire

        def initialize(rim, tire)
          @rim  = rim
          @tire = tire
        end

        def diameter
          rim + (tire * 2)
        end

        def circumference
          diameter * Math::PI
        end
      end

      # Wheelのすべてのインターフェースを満たす完全なスタブ
      class StubbedWheel
        attr_reader :rim, :tire

        def initialize(rim, tire)
          @rim  = rim
          @tire = tire
        end

        def diameter
          rim + (tire * 2)
        end

        def circumference
          diameter * Math::PI
        end
      end

      # あるいはStructで簡潔に定義することもできる
      WheelStub = Struct.new(:rim, :tire) do
        def diameter      = rim + (tire * 2)
        def circumference = diameter * Math::PI
      end
    RUBY
    explanation: "StubbedWheelはWheelのテスト用スタブですが、circumferenceを実装していないため完全な代替として使えません。スタブがオリジナルの全インターフェースを満たさないと、本物を差し替えた際に動作が変わり、テストの信頼性が失われます。"
  }
]

questions.each { |attrs| Question.create!(attrs) }

puts "#{Question.count} 問を作成しました。"
