# frozen_string_literal: true

require_relative "../koza"

module Koza
  class CLI
    CLIError = Class.new(StandardError)

    def self.run(argv, stdout: $stdout, stderr: $stderr)
      new(argv, stdout: stdout, stderr: stderr).run
    end

    def initialize(argv, stdout:, stderr:)
      @argv = argv.dup
      @stdout = stdout
      @stderr = stderr
    end

    def run
      options = parse_options
      source_path = options.fetch(:source_path)
      return print_usage if source_path.nil?

      raise CLIError, "『#{source_path}』なんて噺の台本は見当たらねえぜ。" unless File.exist?(source_path)

      ruby_code = Compiler.new(File.read(source_path, encoding: "UTF-8"), filename: File.basename(source_path)).compile
      output_result(ruby_code, source_path, options)
      0
    rescue CLIError => error
      @stderr.puts "てやんでえ！ #{error.message}"
      1
    rescue Teyandee => error
      @stderr.puts error.message
      1
    end

    private

    def parse_options
      options = { run: false, show: false, out_path: nil, source_path: nil }
      sources = []

      until @argv.empty?
        arg = @argv.shift

        case arg
        when "--run", "-r"
          options[:run] = true
        when "--show", "-s"
          options[:show] = true
        when "-o"
          options[:out_path] = @argv.shift
          raise CLIError, "-o の後ろに出力先を書いとくれ。" unless options[:out_path]
        else
          sources << arg
        end
      end

      raise CLIError, "台本を一つだけ渡しとくれ。" if sources.size > 1

      options.merge(source_path: sources.first)
    end

    def print_usage
      @stdout.puts <<~USAGE
        落語式プログラミング言語『高座 -KOZA-』コンパイラ v#{VERSION}

        使い方:
          koza 噺.seki
          koza 噺.seki -o 出力.rb
          koza 噺.seki --run
          koza 噺.seki --show
      USAGE
      1
    end

    def output_result(ruby_code, source_path, options)
      if options.fetch(:show)
        @stdout.write ruby_code
        return
      end

      if options.fetch(:run)
        eval(ruby_code, TOPLEVEL_BINDING, source_path)
        return
      end

      out_path = options[:out_path] || source_path.sub(/\.[^.]+\z/, "") + ".rb"
      File.write(out_path, ruby_code)
      @stdout.puts "へい、一丁あがり！ 『#{out_path}』に Ruby のコードをこさえときました。"
      @stdout.puts "高座にかけるにゃ、こう打っとくんな:  ruby #{out_path}"
    end
  end
end
