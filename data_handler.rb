# Generic Data Handler for rvdata2 Files
# Usage:
#   ruby data_handler.rb export_json <file.rvdata2> <output.json>
#   ruby data_handler.rb export_yaml <file.rvdata2> <output.yaml>
#   ruby data_handler.rb export_text <file.rvdata2> <output.txt>
#   ruby data_handler.rb export_detailed <file.rvdata2> <output_folder>
#   ruby data_handler.rb import_json <input.json> <output.rvdata2>
#   ruby data_handler.rb list <file.rvdata2>
#   ruby data_handler.rb search <file.rvdata2> <pattern>
#   ruby data_handler.rb view <file.rvdata2> <id>
#
# Supported: Actors, Items, Weapons, Armors, Skills, States, Enemies, Classes,
#            Animations, Tilesets, CommonEvents, Troops, System, MapInfos

require 'json'
require 'yaml'
require 'fileutils'
require_relative 'rpg_maker_data_classes'

class DataHandler
  attr_reader :data, :file_type

  FILE_TYPES = {
    'Actors' => :array, 'Animations' => :array, 'Armors' => :array, 'Classes' => :array,
    'CommonEvents' => :array, 'Enemies' => :array, 'Items' => :array, 'Skills' => :array,
    'States' => :array, 'Tilesets' => :array, 'Troops' => :array, 'Weapons' => :array,
    'System' => :single, 'MapInfos' => :hash
  }

  def initialize; @data = nil; @file_type = nil; @original_file = nil; end

  def load(file_path)
    return puts("Error: File not found: #{file_path}") || false unless File.exist?(file_path)
    @original_file = file_path
    @file_type = FILE_TYPES.keys.find { |t| File.basename(file_path, '.rvdata2').downcase == t.downcase }
    @data = File.open(file_path, 'rb') { |f| Marshal.load(f) }
    puts "Loaded #{file_path} (#{@data.class})"
    true
  rescue => e
    puts "Error: #{e.message}"; false
  end

  def export_to_json(output_file)
    File.write(output_file, JSON.pretty_generate(convert_to_serializable(@data)), encoding: 'UTF-8')
    puts "Exported to JSON: #{output_file}"
  end

  def export_to_yaml(output_file)
    File.write(output_file, convert_to_serializable(@data).to_yaml, encoding: 'UTF-8')
    puts "Exported to YAML: #{output_file}"
  end

  def export_to_text(output_file)
    File.write(output_file, generate_text_report, encoding: 'UTF-8')
    puts "Exported to text: #{output_file}"
  end

  def export_detailed(output_folder)
    FileUtils.mkdir_p(output_folder)
    case @data
    when Array
      index_content = "# Data Index\n\n"
      @data.each_with_index do |item, idx|
        next if item.nil?
        if item.respond_to?(:id) && item.respond_to?(:name)
          filename = sprintf("%04d_%s.json", item.id, sanitize_filename(item.name.to_s))
          index_content << "- [#{item.id}] #{item.name}\n"
        else
          filename = sprintf("%04d.json", idx)
          index_content << "- Entry #{idx}\n"
        end
        File.write(File.join(output_folder, filename), JSON.pretty_generate(convert_to_serializable(item)), encoding: 'UTF-8')
      end
      File.write(File.join(output_folder, '_index.txt'), index_content, encoding: 'UTF-8')
    when Hash
      @data.each { |key, item| File.write(File.join(output_folder, sprintf("%04d_%s.json", key, sanitize_filename(item.respond_to?(:name) ? item.name : ''))), JSON.pretty_generate(convert_to_serializable(item)), encoding: 'UTF-8') }
    else
      File.write(File.join(output_folder, 'data.json'), JSON.pretty_generate(convert_to_serializable(@data)), encoding: 'UTF-8')
    end
    export_to_json(File.join(output_folder, '_raw_data.json'))
    puts "Detailed export complete: #{output_folder}"
  end

  def import_from_json(input_file, output_rvdata2)
    return puts("Error: File not found: #{input_file}") || false unless File.exist?(input_file)
    @data = convert_from_serializable(JSON.parse(File.read(input_file, encoding: 'UTF-8')))
    save(output_rvdata2)
  end

  def save(output_file)
    File.open(output_file, 'wb') { |f| Marshal.dump(@data, f) }
    puts "Saved to: #{output_file}"
    true
  end

  def get_by_id(id)
    case @data
    when Array then @data.find { |item| item&.respond_to?(:id) && item.id == id }
    when Hash then @data[id]
    end
  end

  def search_by_name(pattern)
    regex = Regexp.new(pattern, Regexp::IGNORECASE)
    results = []
    case @data
    when Array
      @data.each_with_index { |item, idx| results << { index: idx, item: item } if item&.respond_to?(:name) && item.name =~ regex }
    when Hash
      @data.each { |key, item| results << { key: key, item: item } if item.respond_to?(:name) && item.name =~ regex }
    end
    results
  end

  def list_entries
    case @data
    when Array
      @data.each_with_index { |item, idx| puts sprintf("[%04d] %s", idx, item.respond_to?(:name) ? "#{item.id}: #{item.name}" : item.class) if item }
    when Hash
      @data.each { |key, item| puts sprintf("[%s] %s", key, item.respond_to?(:name) ? item.name : item.class) }
    else
      puts "Single entry: #{@data.class}"
    end
  end

  def convert_to_serializable(obj, depth = 0)
    return nil if depth > 50
    case obj
    when nil, String, Integer, Float, TrueClass, FalseClass then obj
    when Symbol then obj.to_s
    when Array then obj.map { |item| convert_to_serializable(item, depth + 1) }
    when Hash
      result = {}
      obj.each { |k, v| result[k.to_s] = convert_to_serializable(v, depth + 1) }
      result
    when Table then { '_class' => 'Table', 'xsize' => obj.xsize, 'ysize' => obj.ysize, 'zsize' => obj.zsize, 'data' => obj.data }
    when Color then { '_class' => 'Color', 'red' => obj.red, 'green' => obj.green, 'blue' => obj.blue, 'alpha' => obj.alpha }
    when Tone then { '_class' => 'Tone', 'red' => obj.red, 'green' => obj.green, 'blue' => obj.blue, 'gray' => obj.gray }
    else
      if obj.respond_to?(:to_hash)
        result = obj.to_hash
        result['_class'] = obj.class.to_s
        convert_to_serializable(result, depth + 1)
      elsif obj.respond_to?(:instance_variables)
        result = { '_class' => obj.class.to_s }
        obj.instance_variables.each { |var| result[var.to_s.sub('@', '')] = convert_to_serializable(obj.instance_variable_get(var), depth + 1) }
        result
      else
        obj.to_s
      end
    end
  end

  def convert_from_serializable(data)
    case data
    when nil, String, Integer, Float, TrueClass, FalseClass then data
    when Array then data.map { |item| convert_from_serializable(item) }
    when Hash
      if data['_class']
        reconstruct_object(data)
      else
        data.transform_values { |v| convert_from_serializable(v) }
      end
    else
      data
    end
  end

  private

  def reconstruct_object(hash)
    class_name = hash['_class']
    h = hash.dup.tap { |x| x.delete('_class') }
    case class_name
    when 'Table'
      table = Table.new(h['xsize'] || 1, h['ysize'] || 1, h['zsize'] || 1)
      table.instance_variable_set(:@data, h['data']) if h['data']
      table
    when 'Color' then Color.new(h['red'] || 0, h['green'] || 0, h['blue'] || 0, h['alpha'] || 255)
    when 'Tone' then Tone.new(h['red'] || 0, h['green'] || 0, h['blue'] || 0, h['gray'] || 0)
    when /^RPG::/
      begin
        klass = class_name.split('::').inject(Object) { |o, c| o.const_get(c) }
        obj = klass.new
        h.each { |key, value| obj.send("#{key}=", convert_from_serializable(value)) if obj.respond_to?("#{key}=") }
        obj
      rescue => e
        h
      end
    else
      h
    end
  end

  def generate_text_report
    content = "=" * 80 + "\nData Report: #{@original_file}\nGenerated: #{Time.now}\n" + "=" * 80 + "\n\n"
    case @data
    when Array then @data.each_with_index { |item, idx| content << format_item(item, idx) + "\n" if item }
    when Hash then @data.each { |key, item| content << format_item(item, key) + "\n" }
    else content << format_item(@data)
    end
    content
  end

  def format_item(item, index = nil)
    content = "-" * 60 + "\n"
    content << "Entry ##{index}\n" if index
    content << "ID: #{item.id}\nName: #{item.name}\n" if item.respond_to?(:name) && item.respond_to?(:id)
    if item.respond_to?(:instance_variables)
      item.instance_variables.sort.each { |var| content << "  #{var.to_s.sub('@', '')}: #{item.instance_variable_get(var).inspect[0, 100]}\n" }
    end
    content
  end

  def sanitize_filename(name)
    name.to_s.gsub(/[<>:"\/\\|?*\x00-\x1F]/, '_').gsub(/[\s_]+/, '_').gsub(/^_+|_+$/, '')[0, 50] || 'unnamed'
  end
end

if __FILE__ == $0
  if ARGV.size < 2
    puts "Data Handler for rvdata2 Files\n\nUsage:\n  export_json <file.rvdata2> <output.json>\n  export_yaml <file.rvdata2> <output.yaml>\n  export_text <file.rvdata2> <output.txt>\n  export_detailed <file.rvdata2> <folder>\n  import_json <input.json> <output.rvdata2>\n  list <file.rvdata2>\n  search <file.rvdata2> <pattern>\n  view <file.rvdata2> <id>"
    exit 1
  end
  handler = DataHandler.new
  case ARGV[0].downcase
  when 'export_json' then handler.load(ARGV[1]) && handler.export_to_json(ARGV[2])
  when 'export_yaml' then handler.load(ARGV[1]) && handler.export_to_yaml(ARGV[2])
  when 'export_text' then handler.load(ARGV[1]) && handler.export_to_text(ARGV[2])
  when 'export_detailed' then handler.load(ARGV[1]) && handler.export_detailed(ARGV[2])
  when 'import_json' then handler.import_from_json(ARGV[1], ARGV[2])
  when 'list' then handler.load(ARGV[1]) && handler.list_entries
  when 'search'
    handler.load(ARGV[1])
    results = handler.search_by_name(ARGV[2])
    results.empty? ? puts("No matches.") : results.each { |r| puts "[#{r[:index] || r[:key]}] #{r[:item].respond_to?(:name) ? r[:item].name : r[:item].class}" }
  when 'view'
    handler.load(ARGV[1])
    item = handler.get_by_id(ARGV[2].to_i)
    item ? puts(JSON.pretty_generate(handler.convert_to_serializable(item))) : puts("Not found: #{ARGV[2]}")
  else
    puts "Unknown command: #{ARGV[0]}"
  end
end
