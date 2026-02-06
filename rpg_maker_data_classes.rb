# RPG Maker VX Ace Data Classes
# Required for Marshal deserialization of rvdata2 files

module RPG
  class BaseItem
    attr_accessor :id, :name, :icon_index, :description, :features, :note
    def initialize
      @id = 0; @name = ""; @icon_index = 0; @description = ""; @features = []; @note = ""
    end
    def to_hash
      { 'id' => @id, 'name' => @name, 'icon_index' => @icon_index, 'description' => @description,
        'features' => @features.map { |f| f.respond_to?(:to_hash) ? f.to_hash : f }, 'note' => @note }
    end
  end

  class UsableItem < BaseItem
    attr_accessor :scope, :occasion, :speed, :success_rate, :repeats, :tp_gain, :hit_type, :animation_id, :damage, :effects
    def initialize
      super
      @scope = 0; @occasion = 0; @speed = 0; @success_rate = 100; @repeats = 1
      @tp_gain = 0; @hit_type = 0; @animation_id = 0; @damage = Damage.new; @effects = []
    end
    def to_hash
      super.merge({ 'scope' => @scope, 'occasion' => @occasion, 'speed' => @speed, 'success_rate' => @success_rate,
        'repeats' => @repeats, 'tp_gain' => @tp_gain, 'hit_type' => @hit_type, 'animation_id' => @animation_id,
        'damage' => @damage.respond_to?(:to_hash) ? @damage.to_hash : @damage,
        'effects' => @effects.map { |e| e.respond_to?(:to_hash) ? e.to_hash : e } })
    end
  end

  class EquipItem < BaseItem
    attr_accessor :price, :etype_id, :params
    def initialize
      super; @price = 0; @etype_id = 0; @params = [0] * 8
    end
    def to_hash
      super.merge({ 'price' => @price, 'etype_id' => @etype_id, 'params' => @params })
    end
  end

  class Actor < BaseItem
    attr_accessor :nickname, :class_id, :initial_level, :max_level, :character_name, :character_index, :face_name, :face_index, :equips
    def initialize
      super
      @nickname = ""; @class_id = 1; @initial_level = 1; @max_level = 99
      @character_name = ""; @character_index = 0; @face_name = ""; @face_index = 0; @equips = [0, 0, 0, 0, 0]
    end
    def to_hash
      super.merge({ 'nickname' => @nickname, 'class_id' => @class_id, 'initial_level' => @initial_level,
        'max_level' => @max_level, 'character_name' => @character_name, 'character_index' => @character_index,
        'face_name' => @face_name, 'face_index' => @face_index, 'equips' => @equips })
    end
  end

  class Class < BaseItem
    attr_accessor :exp_params, :params, :learnings
    def initialize
      super; @exp_params = [30, 20, 30, 30]; @params = Table.new(8, 100); @learnings = []
    end
    def to_hash
      super.merge({ 'exp_params' => @exp_params, 'params' => @params.respond_to?(:to_a) ? @params.to_a : @params,
        'learnings' => @learnings.map { |l| l.respond_to?(:to_hash) ? l.to_hash : l } })
    end
    class Learning
      attr_accessor :level, :skill_id, :note
      def initialize; @level = 1; @skill_id = 1; @note = ""; end
      def to_hash; { 'level' => @level, 'skill_id' => @skill_id, 'note' => @note }; end
    end
  end
  Learning = Class::Learning

  class Skill < UsableItem
    attr_accessor :stype_id, :mp_cost, :tp_cost, :message1, :message2, :required_wtype_id1, :required_wtype_id2
    def initialize
      super; @stype_id = 1; @mp_cost = 0; @tp_cost = 0; @message1 = ""; @message2 = ""
      @required_wtype_id1 = 0; @required_wtype_id2 = 0
    end
    def to_hash
      super.merge({ 'stype_id' => @stype_id, 'mp_cost' => @mp_cost, 'tp_cost' => @tp_cost,
        'message1' => @message1, 'message2' => @message2,
        'required_wtype_id1' => @required_wtype_id1, 'required_wtype_id2' => @required_wtype_id2 })
    end
  end

  class Item < UsableItem
    attr_accessor :itype_id, :price, :consumable
    def initialize; super; @itype_id = 1; @price = 0; @consumable = true; end
    def to_hash; super.merge({ 'itype_id' => @itype_id, 'price' => @price, 'consumable' => @consumable }); end
  end

  class Weapon < EquipItem
    attr_accessor :wtype_id, :animation_id
    def initialize; super; @wtype_id = 0; @animation_id = 0; end
    def to_hash; super.merge({ 'wtype_id' => @wtype_id, 'animation_id' => @animation_id }); end
  end

  class Armor < EquipItem
    attr_accessor :atype_id
    def initialize; super; @atype_id = 0; end
    def to_hash; super.merge({ 'atype_id' => @atype_id }); end
  end

  class Enemy < BaseItem
    attr_accessor :battler_name, :battler_hue, :params, :exp, :gold, :drop_items, :actions
    def initialize
      super; @battler_name = ""; @battler_hue = 0; @params = [100, 0, 10, 10, 10, 10, 10, 10]
      @exp = 0; @gold = 0; @drop_items = [DropItem.new, DropItem.new, DropItem.new]; @actions = [Action.new]
    end
    def to_hash
      super.merge({ 'battler_name' => @battler_name, 'battler_hue' => @battler_hue, 'params' => @params,
        'exp' => @exp, 'gold' => @gold,
        'drop_items' => @drop_items.map { |d| d.respond_to?(:to_hash) ? d.to_hash : d },
        'actions' => @actions.map { |a| a.respond_to?(:to_hash) ? a.to_hash : a } })
    end
  end

  class Enemy::DropItem
    attr_accessor :kind, :data_id, :denominator
    def initialize; @kind = 0; @data_id = 1; @denominator = 1; end
    def to_hash; { 'kind' => @kind, 'data_id' => @data_id, 'denominator' => @denominator }; end
  end
  DropItem = Enemy::DropItem

  class Enemy::Action
    attr_accessor :skill_id, :condition_type, :condition_param1, :condition_param2, :rating
    def initialize; @skill_id = 1; @condition_type = 0; @condition_param1 = 0; @condition_param2 = 0; @rating = 5; end
    def to_hash
      { 'skill_id' => @skill_id, 'condition_type' => @condition_type, 'condition_param1' => @condition_param1,
        'condition_param2' => @condition_param2, 'rating' => @rating }
    end
  end

  class State < BaseItem
    attr_accessor :restriction, :priority, :remove_at_battle_end, :remove_by_restriction
    attr_accessor :auto_removal_timing, :min_turns, :max_turns, :remove_by_damage, :chance_by_damage
    attr_accessor :remove_by_walking, :steps_to_remove, :message1, :message2, :message3, :message4
    def initialize
      super; @restriction = 0; @priority = 50; @remove_at_battle_end = false; @remove_by_restriction = false
      @auto_removal_timing = 0; @min_turns = 1; @max_turns = 1; @remove_by_damage = false; @chance_by_damage = 100
      @remove_by_walking = false; @steps_to_remove = 100; @message1 = ""; @message2 = ""; @message3 = ""; @message4 = ""
    end
    def to_hash
      super.merge({ 'restriction' => @restriction, 'priority' => @priority,
        'remove_at_battle_end' => @remove_at_battle_end, 'remove_by_restriction' => @remove_by_restriction,
        'auto_removal_timing' => @auto_removal_timing, 'min_turns' => @min_turns, 'max_turns' => @max_turns,
        'remove_by_damage' => @remove_by_damage, 'chance_by_damage' => @chance_by_damage,
        'remove_by_walking' => @remove_by_walking, 'steps_to_remove' => @steps_to_remove,
        'message1' => @message1, 'message2' => @message2, 'message3' => @message3, 'message4' => @message4 })
    end
  end

  class BaseItem::Feature
    attr_accessor :code, :data_id, :value
    def initialize(code = 0, data_id = 0, value = 0); @code = code; @data_id = data_id; @value = value; end
    def to_hash; { 'code' => @code, 'data_id' => @data_id, 'value' => @value }; end
  end
  Feature = BaseItem::Feature

  class UsableItem::Damage
    attr_accessor :type, :element_id, :formula, :variance, :critical
    def initialize; @type = 0; @element_id = 0; @formula = "0"; @variance = 20; @critical = false; end
    def to_hash; { 'type' => @type, 'element_id' => @element_id, 'formula' => @formula, 'variance' => @variance, 'critical' => @critical }; end
  end
  Damage = UsableItem::Damage

  class UsableItem::Effect
    attr_accessor :code, :data_id, :value1, :value2
    def initialize(code = 0, data_id = 0, value1 = 0, value2 = 0); @code = code; @data_id = data_id; @value1 = value1; @value2 = value2; end
    def to_hash; { 'code' => @code, 'data_id' => @data_id, 'value1' => @value1, 'value2' => @value2 }; end
  end
  Effect = UsableItem::Effect

  class Animation
    attr_accessor :id, :name, :animation1_name, :animation1_hue, :animation2_name, :animation2_hue
    attr_accessor :position, :frame_max, :frames, :timings
    def initialize
      @id = 0; @name = ""; @animation1_name = ""; @animation1_hue = 0; @animation2_name = ""; @animation2_hue = 0
      @position = 1; @frame_max = 1; @frames = [Frame.new]; @timings = []
    end
    def to_hash
      { 'id' => @id, 'name' => @name, 'animation1_name' => @animation1_name, 'animation1_hue' => @animation1_hue,
        'animation2_name' => @animation2_name, 'animation2_hue' => @animation2_hue, 'position' => @position,
        'frame_max' => @frame_max, 'frames' => @frames.map { |f| f.respond_to?(:to_hash) ? f.to_hash : f },
        'timings' => @timings.map { |t| t.respond_to?(:to_hash) ? t.to_hash : t } }
    end
  end

  class Animation::Frame
    attr_accessor :cell_max, :cell_data
    def initialize; @cell_max = 0; @cell_data = Table.new(0, 0) rescue []; end
    def to_hash; { 'cell_max' => @cell_max, 'cell_data' => @cell_data.respond_to?(:to_a) ? @cell_data.to_a : @cell_data }; end
  end

  class Animation::Timing
    attr_accessor :frame, :se, :flash_scope, :flash_color, :flash_duration
    def initialize
      @frame = 0; @se = SE.new; @flash_scope = 0; @flash_color = Color.new(255, 255, 255, 255) rescue [255, 255, 255, 255]; @flash_duration = 5
    end
    def to_hash
      color = @flash_color.respond_to?(:red) ? [@flash_color.red, @flash_color.green, @flash_color.blue, @flash_color.alpha] : @flash_color
      { 'frame' => @frame, 'se' => @se.respond_to?(:to_hash) ? @se.to_hash : @se, 'flash_scope' => @flash_scope, 'flash_color' => color, 'flash_duration' => @flash_duration }
    end
  end

  class AudioFile
    attr_accessor :name, :volume, :pitch
    def initialize(name = "", volume = 100, pitch = 100); @name = name; @volume = volume; @pitch = pitch; end
    def to_hash; { 'name' => @name, 'volume' => @volume, 'pitch' => @pitch }; end
  end

  class BGM < AudioFile
    attr_accessor :pos
    def initialize(name = "", volume = 100, pitch = 100); super; @pos = 0; end
    def to_hash; super.merge({ 'pos' => @pos }); end
  end

  class BGS < AudioFile
    attr_accessor :pos
    def initialize(name = "", volume = 80, pitch = 100); super; @pos = 0; end
    def to_hash; super.merge({ 'pos' => @pos }); end
  end

  class ME < AudioFile; end
  class SE < AudioFile
    def initialize(name = "", volume = 80, pitch = 100); super; end
  end

  class Map
    attr_accessor :display_name, :tileset_id, :width, :height, :scroll_type, :specify_battleback
    attr_accessor :battleback1_name, :battleback2_name, :autoplay_bgm, :bgm, :autoplay_bgs, :bgs
    attr_accessor :disable_dashing, :encounter_list, :encounter_step, :parallax_name
    attr_accessor :parallax_loop_x, :parallax_loop_y, :parallax_sx, :parallax_sy, :parallax_show
    attr_accessor :note, :data, :events
    def initialize(width = 17, height = 13)
      @display_name = ""; @tileset_id = 1; @width = width; @height = height; @scroll_type = 0
      @specify_battleback = false; @battleback1_name = ""; @battleback2_name = ""
      @autoplay_bgm = false; @bgm = BGM.new; @autoplay_bgs = false; @bgs = BGS.new
      @disable_dashing = false; @encounter_list = []; @encounter_step = 30; @parallax_name = ""
      @parallax_loop_x = false; @parallax_loop_y = false; @parallax_sx = 0; @parallax_sy = 0; @parallax_show = false
      @note = ""; @data = Table.new(width, height, 4) rescue []; @events = {}
    end
    def to_hash
      { 'display_name' => @display_name, 'tileset_id' => @tileset_id, 'width' => @width, 'height' => @height,
        'scroll_type' => @scroll_type, 'specify_battleback' => @specify_battleback,
        'battleback1_name' => @battleback1_name, 'battleback2_name' => @battleback2_name,
        'autoplay_bgm' => @autoplay_bgm, 'bgm' => @bgm.respond_to?(:to_hash) ? @bgm.to_hash : @bgm,
        'autoplay_bgs' => @autoplay_bgs, 'bgs' => @bgs.respond_to?(:to_hash) ? @bgs.to_hash : @bgs,
        'disable_dashing' => @disable_dashing,
        'encounter_list' => @encounter_list.map { |e| e.respond_to?(:to_hash) ? e.to_hash : e },
        'encounter_step' => @encounter_step, 'parallax_name' => @parallax_name,
        'parallax_loop_x' => @parallax_loop_x, 'parallax_loop_y' => @parallax_loop_y,
        'parallax_sx' => @parallax_sx, 'parallax_sy' => @parallax_sy, 'parallax_show' => @parallax_show,
        'note' => @note, 'data' => @data.respond_to?(:xsize) ? { 'xsize' => @data.xsize, 'ysize' => @data.ysize, 'zsize' => @data.zsize, 'data' => @data.to_a } : @data,
        'events' => @events.transform_values { |e| e.respond_to?(:to_hash) ? e.to_hash : e } }
    end
  end

  class Map::Encounter
    attr_accessor :troop_id, :weight, :region_set
    def initialize; @troop_id = 1; @weight = 10; @region_set = []; end
    def to_hash; { 'troop_id' => @troop_id, 'weight' => @weight, 'region_set' => @region_set }; end
  end

  class MapInfo
    attr_accessor :name, :parent_id, :order, :expanded, :scroll_x, :scroll_y
    def initialize; @name = ""; @parent_id = 0; @order = 0; @expanded = false; @scroll_x = 0; @scroll_y = 0; end
    def to_hash; { 'name' => @name, 'parent_id' => @parent_id, 'order' => @order, 'expanded' => @expanded, 'scroll_x' => @scroll_x, 'scroll_y' => @scroll_y }; end
  end

  class Event
    attr_accessor :id, :name, :x, :y, :pages
    def initialize(x = 0, y = 0); @id = 0; @name = ""; @x = x; @y = y; @pages = [Event::Page.new]; end
    def to_hash
      { 'id' => @id, 'name' => @name, 'x' => @x, 'y' => @y, 'pages' => @pages.map { |p| p.respond_to?(:to_hash) ? p.to_hash : p } }
    end
  end

  class Event::Page
    attr_accessor :condition, :graphic, :move_type, :move_speed, :move_frequency, :move_route
    attr_accessor :walk_anime, :step_anime, :direction_fix, :through, :priority_type, :trigger, :list
    def initialize
      @condition = Condition.new; @graphic = Graphic.new; @move_type = 0; @move_speed = 3; @move_frequency = 3
      @move_route = MoveRoute.new; @walk_anime = true; @step_anime = false; @direction_fix = false
      @through = false; @priority_type = 0; @trigger = 0; @list = [EventCommand.new]
    end
    def to_hash
      { 'condition' => @condition.respond_to?(:to_hash) ? @condition.to_hash : @condition,
        'graphic' => @graphic.respond_to?(:to_hash) ? @graphic.to_hash : @graphic,
        'move_type' => @move_type, 'move_speed' => @move_speed, 'move_frequency' => @move_frequency,
        'move_route' => @move_route.respond_to?(:to_hash) ? @move_route.to_hash : @move_route,
        'walk_anime' => @walk_anime, 'step_anime' => @step_anime, 'direction_fix' => @direction_fix,
        'through' => @through, 'priority_type' => @priority_type, 'trigger' => @trigger,
        'list' => @list.map { |cmd| cmd.respond_to?(:to_hash) ? cmd.to_hash : cmd } }
    end
  end

  class Event::Page::Condition
    attr_accessor :switch1_valid, :switch2_valid, :variable_valid, :self_switch_valid, :item_valid, :actor_valid
    attr_accessor :switch1_id, :switch2_id, :variable_id, :variable_value, :self_switch_ch, :item_id, :actor_id
    def initialize
      @switch1_valid = false; @switch2_valid = false; @variable_valid = false; @self_switch_valid = false
      @item_valid = false; @actor_valid = false; @switch1_id = 1; @switch2_id = 1; @variable_id = 1
      @variable_value = 0; @self_switch_ch = "A"; @item_id = 1; @actor_id = 1
    end
    def to_hash
      { 'switch1_valid' => @switch1_valid, 'switch2_valid' => @switch2_valid, 'variable_valid' => @variable_valid,
        'self_switch_valid' => @self_switch_valid, 'item_valid' => @item_valid, 'actor_valid' => @actor_valid,
        'switch1_id' => @switch1_id, 'switch2_id' => @switch2_id, 'variable_id' => @variable_id,
        'variable_value' => @variable_value, 'self_switch_ch' => @self_switch_ch, 'item_id' => @item_id, 'actor_id' => @actor_id }
    end
  end

  class Event::Page::Graphic
    attr_accessor :tile_id, :character_name, :character_index, :direction, :pattern
    def initialize; @tile_id = 0; @character_name = ""; @character_index = 0; @direction = 2; @pattern = 1; end
    def to_hash; { 'tile_id' => @tile_id, 'character_name' => @character_name, 'character_index' => @character_index, 'direction' => @direction, 'pattern' => @pattern }; end
  end

  class MoveRoute
    attr_accessor :repeat, :skippable, :wait, :list
    def initialize; @repeat = true; @skippable = false; @wait = false; @list = [MoveCommand.new]; end
    def to_hash; { 'repeat' => @repeat, 'skippable' => @skippable, 'wait' => @wait, 'list' => @list.map { |cmd| cmd.respond_to?(:to_hash) ? cmd.to_hash : cmd } }; end
  end

  class MoveCommand
    attr_accessor :code, :parameters
    def initialize(code = 0, parameters = []); @code = code; @parameters = parameters; end
    def to_hash; { 'code' => @code, 'parameters' => @parameters }; end
  end

  class EventCommand
    attr_accessor :code, :indent, :parameters
    def initialize(code = 0, indent = 0, parameters = []); @code = code; @indent = indent; @parameters = parameters; end
    def to_hash; { 'code' => @code, 'indent' => @indent, 'parameters' => @parameters }; end
  end

  class CommonEvent
    attr_accessor :id, :name, :trigger, :switch_id, :list
    def initialize; @id = 0; @name = ""; @trigger = 0; @switch_id = 1; @list = [EventCommand.new]; end
    def to_hash; { 'id' => @id, 'name' => @name, 'trigger' => @trigger, 'switch_id' => @switch_id, 'list' => @list.map { |cmd| cmd.respond_to?(:to_hash) ? cmd.to_hash : cmd } }; end
  end

  class Troop
    attr_accessor :id, :name, :members, :pages
    def initialize; @id = 0; @name = ""; @members = []; @pages = [Page.new]; end
    def to_hash
      { 'id' => @id, 'name' => @name, 'members' => @members.map { |m| m.respond_to?(:to_hash) ? m.to_hash : m },
        'pages' => @pages.map { |p| p.respond_to?(:to_hash) ? p.to_hash : p } }
    end
  end

  class Troop::Member
    attr_accessor :enemy_id, :x, :y, :hidden
    def initialize; @enemy_id = 1; @x = 0; @y = 0; @hidden = false; end
    def to_hash; { 'enemy_id' => @enemy_id, 'x' => @x, 'y' => @y, 'hidden' => @hidden }; end
  end

  class Troop::Page
    attr_accessor :condition, :span, :list
    def initialize; @condition = Condition.new; @span = 0; @list = [EventCommand.new]; end
    def to_hash; { 'condition' => @condition.respond_to?(:to_hash) ? @condition.to_hash : @condition, 'span' => @span, 'list' => @list.map { |cmd| cmd.respond_to?(:to_hash) ? cmd.to_hash : cmd } }; end
  end

  class Troop::Page::Condition
    attr_accessor :turn_ending, :turn_valid, :enemy_valid, :actor_valid, :switch_valid
    attr_accessor :turn_a, :turn_b, :enemy_index, :enemy_hp, :actor_id, :actor_hp, :switch_id
    def initialize
      @turn_ending = false; @turn_valid = false; @enemy_valid = false; @actor_valid = false; @switch_valid = false
      @turn_a = 0; @turn_b = 0; @enemy_index = 0; @enemy_hp = 50; @actor_id = 1; @actor_hp = 50; @switch_id = 1
    end
    def to_hash
      { 'turn_ending' => @turn_ending, 'turn_valid' => @turn_valid, 'enemy_valid' => @enemy_valid,
        'actor_valid' => @actor_valid, 'switch_valid' => @switch_valid, 'turn_a' => @turn_a, 'turn_b' => @turn_b,
        'enemy_index' => @enemy_index, 'enemy_hp' => @enemy_hp, 'actor_id' => @actor_id, 'actor_hp' => @actor_hp, 'switch_id' => @switch_id }
    end
  end

  class Tileset
    attr_accessor :id, :mode, :name, :tileset_names, :flags, :note
    def initialize
      @id = 0; @mode = 1; @name = ""; @tileset_names = [""] * 9; @flags = Table.new(8192) rescue [0] * 8192; @note = ""
    end
    def to_hash
      { 'id' => @id, 'mode' => @mode, 'name' => @name, 'tileset_names' => @tileset_names,
        'flags' => @flags.respond_to?(:to_a) ? @flags.to_a : @flags, 'note' => @note }
    end
  end

  class System
    attr_accessor :game_title, :version_id, :japanese, :party_members, :currency_unit
    attr_accessor :skill_types, :weapon_types, :armor_types, :elements, :switches, :variables
    attr_accessor :boat, :ship, :airship, :title1_name, :title2_name, :opt_draw_title
    attr_accessor :start_map_id, :start_x, :start_y, :opt_followers, :opt_slip_death, :opt_floor_death
    attr_accessor :opt_display_tp, :opt_extra_exp, :window_tone, :title_bgm, :battle_bgm
    attr_accessor :battle_end_me, :gameover_me, :sounds, :test_battlers, :test_troop_id
    attr_accessor :battleback1_name, :battleback2_name, :battler_name, :battler_hue, :edit_map_id, :magic_number
    def initialize
      @game_title = ""; @version_id = 0; @japanese = false; @party_members = [1]; @currency_unit = ""
      @skill_types = []; @weapon_types = []; @armor_types = []; @elements = []; @switches = []; @variables = []
      @boat = Vehicle.new; @ship = Vehicle.new; @airship = Vehicle.new
      @title1_name = ""; @title2_name = ""; @opt_draw_title = true; @start_map_id = 1; @start_x = 0; @start_y = 0
      @opt_followers = true; @opt_slip_death = false; @opt_floor_death = false; @opt_display_tp = true; @opt_extra_exp = false
      @window_tone = Tone.new(0, 0, 0) rescue [0, 0, 0]; @title_bgm = BGM.new; @battle_bgm = BGM.new
      @battle_end_me = ME.new; @gameover_me = ME.new; @sounds = []; @test_battlers = []; @test_troop_id = 1
      @battleback1_name = ""; @battleback2_name = ""; @battler_name = ""; @battler_hue = 0; @edit_map_id = 1; @magic_number = 0
    end
    def to_hash
      tone = if @window_tone.respond_to?(:red)
        gray = (@window_tone.gray rescue 0)
        [@window_tone.red, @window_tone.green, @window_tone.blue, gray]
      else
        @window_tone
      end
      { 'game_title' => @game_title, 'version_id' => @version_id, 'japanese' => @japanese,
        'party_members' => @party_members, 'currency_unit' => @currency_unit, 'skill_types' => @skill_types,
        'weapon_types' => @weapon_types, 'armor_types' => @armor_types, 'elements' => @elements,
        'switches' => @switches, 'variables' => @variables,
        'boat' => @boat.respond_to?(:to_hash) ? @boat.to_hash : @boat,
        'ship' => @ship.respond_to?(:to_hash) ? @ship.to_hash : @ship,
        'airship' => @airship.respond_to?(:to_hash) ? @airship.to_hash : @airship,
        'title1_name' => @title1_name, 'title2_name' => @title2_name, 'opt_draw_title' => @opt_draw_title,
        'start_map_id' => @start_map_id, 'start_x' => @start_x, 'start_y' => @start_y,
        'opt_followers' => @opt_followers, 'opt_slip_death' => @opt_slip_death, 'opt_floor_death' => @opt_floor_death,
        'opt_display_tp' => @opt_display_tp, 'opt_extra_exp' => @opt_extra_exp, 'window_tone' => tone,
        'title_bgm' => @title_bgm.respond_to?(:to_hash) ? @title_bgm.to_hash : @title_bgm,
        'battle_bgm' => @battle_bgm.respond_to?(:to_hash) ? @battle_bgm.to_hash : @battle_bgm,
        'battle_end_me' => @battle_end_me.respond_to?(:to_hash) ? @battle_end_me.to_hash : @battle_end_me,
        'gameover_me' => @gameover_me.respond_to?(:to_hash) ? @gameover_me.to_hash : @gameover_me,
        'sounds' => @sounds.map { |s| s.respond_to?(:to_hash) ? s.to_hash : s },
        'test_battlers' => @test_battlers.map { |t| t.respond_to?(:to_hash) ? t.to_hash : t },
        'test_troop_id' => @test_troop_id, 'battleback1_name' => @battleback1_name, 'battleback2_name' => @battleback2_name,
        'battler_name' => @battler_name, 'battler_hue' => @battler_hue, 'edit_map_id' => @edit_map_id, 'magic_number' => @magic_number }
    end
  end

  class System::Vehicle
    attr_accessor :character_name, :character_index, :bgm, :start_map_id, :start_x, :start_y
    def initialize; @character_name = ""; @character_index = 0; @bgm = BGM.new; @start_map_id = 0; @start_x = 0; @start_y = 0; end
    def to_hash; { 'character_name' => @character_name, 'character_index' => @character_index, 'bgm' => @bgm.respond_to?(:to_hash) ? @bgm.to_hash : @bgm, 'start_map_id' => @start_map_id, 'start_x' => @start_x, 'start_y' => @start_y }; end
  end
  Vehicle = System::Vehicle

  class System::TestBattler
    attr_accessor :actor_id, :level, :equips
    def initialize; @actor_id = 1; @level = 1; @equips = [0, 0, 0, 0, 0]; end
    def to_hash; { 'actor_id' => @actor_id, 'level' => @level, 'equips' => @equips }; end
  end
  TestBattler = System::TestBattler

  class System::Terms
    attr_accessor :basic, :params, :etypes, :commands
    def initialize; @basic = []; @params = []; @etypes = []; @commands = []; end
    def to_hash; { 'basic' => @basic, 'params' => @params, 'etypes' => @etypes, 'commands' => @commands }; end
  end
  Terms = System::Terms
end

class Table
  attr_reader :xsize, :ysize, :zsize, :data
  def initialize(xsize, ysize = 1, zsize = 1)
    @xsize = xsize; @ysize = ysize; @zsize = zsize; @data = Array.new(xsize * ysize * zsize, 0)
  end
  def [](x, y = 0, z = 0); @data[x + y * @xsize + z * @xsize * @ysize]; end
  def []=(x, y = 0, z = 0, value = nil)
    value, z = z, 0 if value.nil?
    @data[x + y * @xsize + z * @xsize * @ysize] = value
  end
  def resize(xsize, ysize = 1, zsize = 1); @xsize = xsize; @ysize = ysize; @zsize = zsize; @data = Array.new(xsize * ysize * zsize, 0); end
  def to_a; @data.dup; end
  def _dump(depth = 0); [@zsize > 1 ? 3 : (@ysize > 1 ? 2 : 1), @xsize, @ysize, @zsize, @data.size].pack('L5') + @data.pack('s*'); end
  def self._load(data)
    dim, xsize, ysize, zsize, num = data[0, 20].unpack('L5')
    table = Table.new(xsize, ysize, zsize)
    table.instance_variable_set(:@data, data[20..-1].unpack('s*'))
    table
  end
end

class Color
  attr_accessor :red, :green, :blue, :alpha
  def initialize(red = 0, green = 0, blue = 0, alpha = 255); @red = red; @green = green; @blue = blue; @alpha = alpha; end
  def set(red, green = nil, blue = nil, alpha = nil)
    if red.is_a?(Color); @red = red.red; @green = red.green; @blue = red.blue; @alpha = red.alpha
    else @red = red; @green = green || 0; @blue = blue || 0; @alpha = alpha || 255; end
  end
  def to_a; [@red, @green, @blue, @alpha]; end
  def _dump(depth = 0); [@red, @green, @blue, @alpha].pack('D4'); end
  def self._load(data); Color.new(*data.unpack('D4')); end
end

class Tone
  attr_accessor :red, :green, :blue, :gray
  def initialize(red = 0, green = 0, blue = 0, gray = 0); @red = red; @green = green; @blue = blue; @gray = gray; end
  def set(red, green = nil, blue = nil, gray = nil)
    if red.is_a?(Tone); @red = red.red; @green = red.green; @blue = red.blue; @gray = red.gray
    else @red = red; @green = green || 0; @blue = blue || 0; @gray = gray || 0; end
  end
  def to_a; [@red, @green, @blue, @gray]; end
  def _dump(depth = 0); [@red, @green, @blue, @gray].pack('D4'); end
  def self._load(data); Tone.new(*data.unpack('D4')); end
end
