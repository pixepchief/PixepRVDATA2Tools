# Scripts.rvdata2 Handler
# Usage:
#   ruby scripts_handler.rb extract <Scripts.rvdata2> <output_folder>
#   ruby scripts_handler.rb extract_single <Scripts.rvdata2> <output.rb>
#   ruby scripts_handler.rb compile <input_folder> <Scripts.rvdata2>
#   ruby scripts_handler.rb list <Scripts.rvdata2>
#   ruby scripts_handler.rb search <Scripts.rvdata2> <pattern>
#   ruby scripts_handler.rb view <Scripts.rvdata2> <index>

require 'zlib'
require 'fileutils'
require 'json'

class ScriptsHandler
  attr_reader :scripts
  def initialize; @scripts = []; end

  def load(file_path)
    return puts("Error: File not found: #{file_path}") || false unless File.exist?(file_path)
    @scripts = File.open(file_path, 'rb') { |f| Marshal.load(f) }
    puts "Loaded #{@scripts.size} scripts from #{file_path}"
    true
  rescue => e
    puts "Error loading scripts: #{e.message}"; false
  end

  def extract_to_folder(output_folder)
    FileUtils.mkdir_p(output_folder)
    manifest = []
    @scripts.each_with_index do |script, index|
      id, name, compressed_data = script
      code = begin
        c = Zlib::Inflate.inflate(compressed_data)
        c.force_encoding('UTF-8').encode('UTF-8', invalid: :replace, undef: :replace, replace: '').gsub("\r\n", "\n").gsub("\r", "\n")
      rescue; "" end
      safe_name = sanitize_filename(name)
      safe_name = "unnamed_#{index}" if safe_name.empty?
      filename = sprintf("%04d_%s.rb", index, safe_name)
      File.write(File.join(output_folder, filename), code, encoding: 'UTF-8')
      manifest << { 'index' => index, 'id' => id, 'name' => name, 'filename' => filename }
      puts "Extracted: #{filename}"
    end
    File.write(File.join(output_folder, '_manifest.json'), JSON.pretty_generate(manifest))
    puts "\nManifest saved. Total scripts extracted: #{@scripts.size}"
    manifest
  end

  def extract_to_single_file(output_file)
    content = ""
    @scripts.each_with_index do |script, index|
      id, name, compressed_data = script
      code = begin
        c = Zlib::Inflate.inflate(compressed_data)
        c.force_encoding('UTF-8').encode('UTF-8', invalid: :replace, undef: :replace, replace: '').gsub("\r\n", "\n").gsub("\r", "\n")
      rescue; "" end
      content << "#{'=' * 78}\n# Script #{index}: #{name} (ID: #{id})\n#{'=' * 78}\n\n#{code}\n\n"
    end
    File.write(output_file, content, encoding: 'UTF-8')
    puts "All scripts extracted to: #{output_file}"
  end

  def compile_from_folder(input_folder, output_file)
    manifest_path = File.join(input_folder, '_manifest.json')
    return puts("Error: Manifest not found: #{manifest_path}") || false unless File.exist?(manifest_path)
    manifest = JSON.parse(File.read(manifest_path))
    @scripts = []
    manifest.each do |entry|
      file_path = File.join(input_folder, entry['filename'])
      if File.exist?(file_path)
        code = File.read(file_path, encoding: 'UTF-8')
        @scripts << [entry['id'], entry['name'], Zlib::Deflate.deflate(code, Zlib::BEST_COMPRESSION)]
        puts "Compiled: #{entry['filename']}"
      else
        @scripts << [entry['id'], entry['name'], Zlib::Deflate.deflate("", Zlib::BEST_COMPRESSION)]
      end
    end
    save(output_file)
  end

  def save(output_file)
    File.open(output_file, 'wb') { |f| Marshal.dump(@scripts, f) }
    puts "Scripts saved to: #{output_file} (#{@scripts.size} scripts)"
    true
  end

  def list_scripts
    @scripts.each_with_index do |script, index|
      id, name, compressed = script
      size = (Zlib::Inflate.inflate(compressed).bytesize rescue -1)
      puts sprintf("[%04d] ID: %d, Name: %s, Size: %d bytes", index, id, name, size)
    end
  end

  def search(pattern)
    regex = Regexp.new(pattern, Regexp::IGNORECASE)
    results = []
    @scripts.each_with_index do |script, index|
      id, name, compressed = script
      if name =~ regex
        results << { index: index, id: id, name: name, match_type: :name }
      else
        code = (Zlib::Inflate.inflate(compressed).force_encoding('UTF-8') rescue "")
        results << { index: index, id: id, name: name, match_type: :content } if code =~ regex
      end
    end
    results
  end

  def get_script_code(index)
    return nil if index < 0 || index >= @scripts.size
    _, _, compressed = @scripts[index]
    Zlib::Inflate.inflate(compressed).force_encoding('UTF-8') rescue nil
  end

  private
  def sanitize_filename(name)
    name.gsub(/[<>:"\/\\|?*\x00-\x1F]/, '_').gsub(/[\s_]+/, '_').gsub(/^_+|_+$/, '')[0, 100]
  end
end

if __FILE__ == $0
  if ARGV.size < 2
    puts "Scripts.rvdata2 Handler\n\nUsage:\n  extract <Scripts.rvdata2> <folder>  - Extract to folder\n  extract_single <file> <output.rb>   - Extract to single file\n  compile <folder> <Scripts.rvdata2>  - Compile from folder\n  list <Scripts.rvdata2>              - List scripts\n  search <Scripts.rvdata2> <pattern>  - Search scripts\n  view <Scripts.rvdata2> <index>      - View script"
    exit 1
  end
  handler = ScriptsHandler.new
  case ARGV[0].downcase
  when 'extract'
    handler.load(ARGV[1]) && handler.extract_to_folder(ARGV[2])
  when 'extract_single'
    handler.load(ARGV[1]) && handler.extract_to_single_file(ARGV[2])
  when 'compile'
    handler.compile_from_folder(ARGV[1], ARGV[2])
  when 'list'
    handler.load(ARGV[1]) && handler.list_scripts
  when 'search'
    handler.load(ARGV[1])
    results = handler.search(ARGV[2])
    results.empty? ? puts("No matches found.") : results.each { |r| puts sprintf("[%04d] %s (in %s)", r[:index], r[:name], r[:match_type]) }
  when 'view'
    handler.load(ARGV[1]) && puts(handler.get_script_code(ARGV[2].to_i))
  else
    puts "Unknown command: #{ARGV[0]}"
  end
end
