# Map Handler for rvdata2 Files
# Usage:
#   ruby map_handler.rb export <MapXXX.rvdata2> <output_folder>
#   ruby map_handler.rb import <input_folder> <MapXXX.rvdata2>
#   ruby map_handler.rb info <MapXXX.rvdata2>

require 'json'
require 'fileutils'
require_relative 'rpg_maker_data_classes'

class MapHandler
  attr_reader :map, :map_id

  EVENT_COMMANDS = {
    0 => 'Empty', 101 => 'Show Text (Face)', 102 => 'Show Choices', 103 => 'Input Number',
    104 => 'Select Key Item', 105 => 'Show Scrolling Text', 108 => 'Comment', 111 => 'Conditional Branch',
    112 => 'Loop', 113 => 'Break Loop', 115 => 'Exit Event Processing', 117 => 'Common Event',
    118 => 'Label', 119 => 'Jump to Label', 121 => 'Control Switches', 122 => 'Control Variables',
    123 => 'Control Self Switch', 124 => 'Control Timer', 125 => 'Change Gold', 126 => 'Change Items',
    127 => 'Change Weapons', 128 => 'Change Armors', 129 => 'Change Party Member',
    201 => 'Transfer Player', 202 => 'Set Vehicle Location', 203 => 'Set Event Location',
    204 => 'Scroll Map', 205 => 'Set Move Route', 211 => 'Change Transparency', 212 => 'Show Animation',
    221 => 'Fadeout Screen', 222 => 'Fadein Screen', 223 => 'Tint Screen', 230 => 'Wait',
    231 => 'Show Picture', 241 => 'Play BGM', 245 => 'Play BGS', 249 => 'Play ME', 250 => 'Play SE',
    301 => 'Battle Processing', 302 => 'Shop Processing', 311 => 'Change HP', 312 => 'Change MP',
    314 => 'Recover All', 315 => 'Change EXP', 316 => 'Change Level', 355 => 'Script',
    401 => 'Show Text (Line)', 402 => 'When [Choice]', 403 => 'When Cancel', 404 => 'End Choices',
    408 => 'Comment (Line)', 411 => 'Else', 412 => 'End Conditional', 655 => 'Script (Line)'
  }

  def initialize; @map = nil; @map_id = nil; end

  def load(file_path)
    return puts("Error: File not found: #{file_path}") || false unless File.exist?(file_path)
    @map_id = $1.to_i if File.basename(file_path, '.rvdata2') =~ /Map(\d+)/i
    @map = File.open(file_path, 'rb') { |f| Marshal.load(f) }
    puts "Loaded map: #{file_path} (#{@map.width}x#{@map.height}, #{@map.events.size} events)"
    true
  rescue => e
    puts "Error: #{e.message}"; false
  end

  def export_detailed(output_folder)
    FileUtils.mkdir_p(output_folder)
    export_properties(File.join(output_folder, 'map_properties.json'))
    export_tile_data(File.join(output_folder, 'tile_data.json'))
    export_tile_visual(File.join(output_folder, 'tile_visual.txt'))
    export_events(File.join(output_folder, 'events'))
    export_report(File.join(output_folder, 'map_report.txt'))
    puts "Map exported to: #{output_folder}"
  end

  def export_properties(output_file)
    props = {
      'display_name' => @map.display_name, 'tileset_id' => @map.tileset_id,
      'width' => @map.width, 'height' => @map.height, 'scroll_type' => @map.scroll_type,
      'specify_battleback' => @map.specify_battleback,
      'battleback1_name' => @map.battleback1_name, 'battleback2_name' => @map.battleback2_name,
      'autoplay_bgm' => @map.autoplay_bgm, 'bgm' => audio_to_hash(@map.bgm),
      'autoplay_bgs' => @map.autoplay_bgs, 'bgs' => audio_to_hash(@map.bgs),
      'disable_dashing' => @map.disable_dashing,
      'encounter_list' => @map.encounter_list.map { |e| { 'troop_id' => e.troop_id, 'weight' => e.weight, 'region_set' => e.region_set } },
      'encounter_step' => @map.encounter_step, 'parallax_name' => @map.parallax_name,
      'parallax_loop_x' => @map.parallax_loop_x, 'parallax_loop_y' => @map.parallax_loop_y,
      'parallax_sx' => @map.parallax_sx, 'parallax_sy' => @map.parallax_sy,
      'parallax_show' => @map.parallax_show, 'note' => @map.note
    }
    File.write(output_file, JSON.pretty_generate(props), encoding: 'UTF-8')
  end

  def export_tile_data(output_file)
    tile_data = { 'width' => @map.width, 'height' => @map.height, 'layers' => [] }
    data = @map.data
    if data.respond_to?(:xsize)
      4.times do |z|
        layer = []
        @map.height.times { |y| row = []; @map.width.times { |x| row << data[x, y, z] }; layer << row }
        tile_data['layers'] << { 'index' => z, 'name' => %w[Ground\ A Ground\ B Shadow Region][z], 'data' => layer }
      end
    end
    File.write(output_file, JSON.pretty_generate(tile_data), encoding: 'UTF-8')
  end

  def export_tile_visual(output_file)
    content = "Map: #{@map.display_name.empty? ? 'Unnamed' : @map.display_name}\nSize: #{@map.width}x#{@map.height}\n\n"
    data = @map.data
    return unless data.respond_to?(:xsize)
    [0, 1].each do |z|
      content << "Layer #{z}:\n"
      @map.height.times { |y| @map.width.times { |x| content << (data[x, y, z] == 0 ? ".." : sprintf("%02X", data[x, y, z] % 256)) }; content << "\n" }
      content << "\n"
    end
    content << "Events:\n"
    grid = Array.new(@map.height) { Array.new(@map.width, "..") }
    @map.events.each { |id, e| grid[e.y][e.x] = sprintf("%02d", id % 100) if e.x >= 0 && e.x < @map.width && e.y >= 0 && e.y < @map.height }
    grid.each { |row| content << row.join("") + "\n" }
    File.write(output_file, content, encoding: 'UTF-8')
  end

  def export_events(output_folder)
    FileUtils.mkdir_p(output_folder)
    @map.events.each do |id, event|
      File.write(File.join(output_folder, sprintf("event_%03d_%s.json", id, sanitize_filename(event.name))), JSON.pretty_generate(event_to_hash(event)), encoding: 'UTF-8')
      File.write(File.join(output_folder, sprintf("event_%03d_%s.txt", id, sanitize_filename(event.name))), generate_event_text(event), encoding: 'UTF-8')
    end
    File.write(File.join(output_folder, '_event_list.json'), JSON.pretty_generate(@map.events.map { |id, e| { 'id' => id, 'name' => e.name, 'x' => e.x, 'y' => e.y, 'pages' => e.pages.size } }), encoding: 'UTF-8')
  end

  def export_report(output_file)
    content = "MAP REPORT\n#{'=' * 60}\n"
    content << "Name: #{@map.display_name.empty? ? '(none)' : @map.display_name}\n"
    content << "Size: #{@map.width}x#{@map.height}\nTileset: #{@map.tileset_id}\n"
    content << "BGM: #{@map.autoplay_bgm ? @map.bgm.name : '(none)'}\n"
    content << "Events: #{@map.events.size}\n\n"
    @map.events.each { |id, e| content << sprintf("[%03d] %s at (%d,%d) - %d pages\n", id, e.name, e.x, e.y, e.pages.size) }
    File.write(output_file, content, encoding: 'UTF-8')
  end

  def import_from_folder(input_folder, output_file)
    props_file = File.join(input_folder, 'map_properties.json')
    apply_properties(JSON.parse(File.read(props_file, encoding: 'UTF-8'))) if File.exist?(props_file)
    tile_file = File.join(input_folder, 'tile_data.json')
    apply_tile_data(JSON.parse(File.read(tile_file, encoding: 'UTF-8'))) if File.exist?(tile_file)
    events_folder = File.join(input_folder, 'events')
    import_events(events_folder) if Dir.exist?(events_folder)
    save(output_file)
  end

  def save(output_file)
    File.open(output_file, 'wb') { |f| Marshal.dump(@map, f) }
    puts "Map saved to: #{output_file}"
    true
  end

  private

  def event_to_hash(event)
    { 'id' => event.id, 'name' => event.name, 'x' => event.x, 'y' => event.y,
      'pages' => event.pages.map { |p| page_to_hash(p) } }
  end

  def page_to_hash(page)
    { 'condition' => condition_to_hash(page.condition), 'graphic' => graphic_to_hash(page.graphic),
      'move_type' => page.move_type, 'move_speed' => page.move_speed, 'move_frequency' => page.move_frequency,
      'move_route' => { 'repeat' => page.move_route.repeat, 'skippable' => page.move_route.skippable, 'wait' => page.move_route.wait,
        'list' => page.move_route.list.map { |c| { 'code' => c.code, 'parameters' => c.parameters } } },
      'walk_anime' => page.walk_anime, 'step_anime' => page.step_anime, 'direction_fix' => page.direction_fix,
      'through' => page.through, 'priority_type' => page.priority_type, 'trigger' => page.trigger,
      'list' => page.list.map { |cmd| { 'code' => cmd.code, 'indent' => cmd.indent, 'parameters' => serialize_parameters(cmd.parameters) } } }
  end

  def condition_to_hash(c)
    { 'switch1_valid' => c.switch1_valid, 'switch2_valid' => c.switch2_valid, 'variable_valid' => c.variable_valid,
      'self_switch_valid' => c.self_switch_valid, 'item_valid' => c.item_valid, 'actor_valid' => c.actor_valid,
      'switch1_id' => c.switch1_id, 'switch2_id' => c.switch2_id, 'variable_id' => c.variable_id,
      'variable_value' => c.variable_value, 'self_switch_ch' => c.self_switch_ch, 'item_id' => c.item_id, 'actor_id' => c.actor_id }
  end

  def graphic_to_hash(g)
    { 'tile_id' => g.tile_id, 'character_name' => g.character_name, 'character_index' => g.character_index,
      'direction' => g.direction, 'pattern' => g.pattern }
  end

  def serialize_parameters(params)
    params.map do |p|
      case p
      when RPG::BGM, RPG::BGS, RPG::ME, RPG::SE
        { '_class' => p.class.to_s, 'name' => p.name, 'volume' => p.volume, 'pitch' => p.pitch }
      when Tone then { '_class' => 'Tone', 'red' => p.red, 'green' => p.green, 'blue' => p.blue, 'gray' => p.gray }
      when Color then { '_class' => 'Color', 'red' => p.red, 'green' => p.green, 'blue' => p.blue, 'alpha' => p.alpha }
      when RPG::MoveRoute then { '_class' => 'RPG::MoveRoute', 'repeat' => p.repeat, 'skippable' => p.skippable, 'wait' => p.wait, 'list' => p.list.map { |c| { 'code' => c.code, 'parameters' => c.parameters } } }
      when RPG::MoveCommand then { '_class' => 'RPG::MoveCommand', 'code' => p.code, 'parameters' => p.parameters }
      when Array then serialize_parameters(p)
      else p.respond_to?(:to_hash) ? p.to_hash.merge('_class' => p.class.to_s) : p
      end
    end
  end

  def generate_event_text(event)
    content = "Event: #{event.name} (ID: #{event.id}) at (#{event.x}, #{event.y})\n#{'=' * 50}\n"
    event.pages.each_with_index do |page, idx|
      content << "\nPage #{idx + 1}\n#{'-' * 40}\n"
      content << "Trigger: #{%w[Action Player\ Touch Event\ Touch Autorun Parallel][page.trigger]}\n"
      content << "Commands:\n"
      page.list.each_with_index do |cmd, i|
        indent = "  " * (cmd.indent + 1)
        content << sprintf("  %03d: %s%s\n", i, indent, EVENT_COMMANDS[cmd.code] || "Code #{cmd.code}")
      end
    end
    content
  end

  def audio_to_hash(a)
    return nil unless a
    { 'name' => a.name, 'volume' => a.volume, 'pitch' => a.pitch, 'pos' => (a.pos rescue 0) }
  end

  def sanitize_filename(name)
    name.to_s.gsub(/[<>:"\/\\|?*\x00-\x1F]/, '_').gsub(/[\s_]+/, '_').gsub(/^_+|_+$/, '')[0, 30] || 'unnamed'
  end

  def apply_properties(props)
    props.each do |key, value|
      case key
      when 'bgm' then @map.bgm = RPG::BGM.new(value['name'] || '', value['volume'] || 100, value['pitch'] || 100) if value
      when 'bgs' then @map.bgs = RPG::BGS.new(value['name'] || '', value['volume'] || 80, value['pitch'] || 100) if value
      when 'encounter_list' then @map.encounter_list = value.map { |e| enc = RPG::Map::Encounter.new; enc.troop_id = e['troop_id']; enc.weight = e['weight']; enc.region_set = e['region_set'] || []; enc }
      else @map.send("#{key}=", value) if @map.respond_to?("#{key}=")
      end
    end
  end

  def apply_tile_data(tile_data)
    return unless tile_data['layers']
    @map.data = Table.new(tile_data['width'] || @map.width, tile_data['height'] || @map.height, 4)
    tile_data['layers'].each do |layer|
      layer['data'].each_with_index { |row, y| row.each_with_index { |tile, x| @map.data[x, y, layer['index']] = tile } }
    end
  end

  def import_events(events_folder)
    @map.events = {}
    Dir.glob(File.join(events_folder, 'event_*.json')).each do |file|
      data = JSON.parse(File.read(file, encoding: 'UTF-8'))
      event = hash_to_event(data)
      @map.events[event.id] = event
    end
  end

  def hash_to_event(h)
    event = RPG::Event.new(h['x'] || 0, h['y'] || 0)
    event.id = h['id'] || 0
    event.name = h['name'] || ''
    event.pages = (h['pages'] || []).map { |p| hash_to_page(p) }
    event
  end

  def hash_to_page(h)
    page = RPG::Event::Page.new
    page.condition = hash_to_condition(h['condition']) if h['condition']
    page.graphic = hash_to_graphic(h['graphic']) if h['graphic']
    page.move_type = h['move_type'] || 0
    page.move_speed = h['move_speed'] || 3
    page.move_frequency = h['move_frequency'] || 3
    page.walk_anime = h['walk_anime'] != false
    page.step_anime = h['step_anime'] == true
    page.direction_fix = h['direction_fix'] == true
    page.through = h['through'] == true
    page.priority_type = h['priority_type'] || 0
    page.trigger = h['trigger'] || 0
    page.move_route = hash_to_move_route(h['move_route']) if h['move_route']
    page.list = (h['list'] || []).map { |cmd| RPG::EventCommand.new(cmd['code'] || 0, cmd['indent'] || 0, deserialize_parameters(cmd['parameters'] || [])) }
    page.list << RPG::EventCommand.new if page.list.empty?
    page
  end

  def hash_to_condition(h)
    c = RPG::Event::Page::Condition.new
    h.each { |k, v| c.send("#{k}=", v) if c.respond_to?("#{k}=") }
    c
  end

  def hash_to_graphic(h)
    g = RPG::Event::Page::Graphic.new
    h.each { |k, v| g.send("#{k}=", v) if g.respond_to?("#{k}=") }
    g
  end

  def hash_to_move_route(h)
    r = RPG::MoveRoute.new
    r.repeat = h['repeat'] != false
    r.skippable = h['skippable'] == true
    r.wait = h['wait'] == true
    r.list = (h['list'] || []).map { |c| RPG::MoveCommand.new(c['code'] || 0, c['parameters'] || []) }
    r.list << RPG::MoveCommand.new if r.list.empty?
    r
  end

  def deserialize_parameters(params)
    return params unless params.is_a?(Array)
    params.map do |p|
      if p.is_a?(Hash)
        case p['_class']
        when 'RPG::BGM' then RPG::BGM.new(p['name'] || '', p['volume'] || 80, p['pitch'] || 100)
        when 'RPG::BGS' then RPG::BGS.new(p['name'] || '', p['volume'] || 80, p['pitch'] || 100)
        when 'RPG::ME' then RPG::ME.new(p['name'] || '', p['volume'] || 80, p['pitch'] || 100)
        when 'RPG::SE' then RPG::SE.new(p['name'] || '', p['volume'] || 80, p['pitch'] || 100)
        when 'Tone' then Tone.new(p['red'] || 0, p['green'] || 0, p['blue'] || 0, p['gray'] || 0)
        when 'Color' then Color.new(p['red'] || 0, p['green'] || 0, p['blue'] || 0, p['alpha'] || 255)
        when 'RPG::MoveRoute' then hash_to_move_route(p)
        when 'RPG::MoveCommand' then RPG::MoveCommand.new(p['code'] || 0, p['parameters'] || [])
        else
          p.key?('name') && p.key?('volume') ? RPG::BGM.new(p['name'], p['volume'], p['pitch']) :
          p.key?('red') && p.key?('gray') ? Tone.new(p['red'], p['green'], p['blue'], p['gray']) :
          p.key?('red') && p.key?('alpha') ? Color.new(p['red'], p['green'], p['blue'], p['alpha']) : p
        end
      elsif p.is_a?(Array)
        deserialize_parameters(p)
      else
        p
      end
    end
  end
end

if __FILE__ == $0
  if ARGV.size < 2
    puts "Map Handler for rvdata2 Files\n\nUsage:\n  export <MapXXX.rvdata2> <folder>  - Export map\n  import <folder> <MapXXX.rvdata2>  - Import map\n  info <MapXXX.rvdata2>             - Show map info"
    exit 1
  end
  handler = MapHandler.new
  case ARGV[0].downcase
  when 'export' then handler.load(ARGV[1]) && handler.export_detailed(ARGV[2])
  when 'import'
    handler.instance_variable_set(:@map, RPG::Map.new)
    handler.import_from_folder(ARGV[1], ARGV[2])
  when 'info'
    handler.load(ARGV[1])
    puts "\nName: #{handler.map.display_name}\nSize: #{handler.map.width}x#{handler.map.height}\nTileset: #{handler.map.tileset_id}\nEvents: #{handler.map.events.size}"
  else
    puts "Unknown command: #{ARGV[0]}"
  end
end
