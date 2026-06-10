# frozen_string_literal: true

module Koza
  class Teyandee < StandardError; end

  class Compiler
    include ExpressionCompiler
    include StatementCompiler

    def initialize(source, filename: "(高座)")
      @source = source
      @filename = filename
      @out = []
      @stack = []
      @makura = false
      @sage = false
      @line_no = 0
    end

    def compile
      @out = [RUNTIME_PRELUDE, ""]
      @stack = []
      @makura = false
      @sage = false

      @source.each_line.with_index(1) do |raw_line, line_no|
        @line_no = line_no
        line = normalize_line(raw_line)
        next if ignorable_line?(line)

        compile_line(line)
      end

      validate_finished_story
      @out.join("\n") + "\n"
    end

    private

    def normalize_line(raw_line)
      raw_line.gsub(/\A[\s　]+|[\s　]+\z/, "").sub(/[。、]\z/, "")
    end

    def ignorable_line?(line)
      line.empty? || line.start_with?("※") || line.match?(/\A（.*）\z/)
    end

    def compile_line(line)
      unless @makura
        return open_story(line) if line.match?(/一席/)

        teyandee "まくらも振らずに噺を始める奴があるかい。最初の行は" \
                 "『えー、毎度ばかばかしいお笑いを一席。』てな具合に、『一席』と切り出しとくんな。"
      end

      if @sage
        teyandee "『お後がよろしいようで』と締めたあとに、まだ喋ろうってのかい。野暮ってもんだぜ。"
      end

      compile_statement(line)
    end

    def open_story(_line)
      @makura = true
    end

    def validate_finished_story
      @line_no = @source.lines.size
      teyandee "まくらだけ振って噺の中身がねえとは、こりゃ一本取られたね。" unless @makura

      unless @stack.empty?
        teyandee "『これでおしまい。』が #{@stack.size} つ足りねえや。広げた風呂敷はちゃんと畳んどくれ。"
      end

      unless @sage
        teyandee "サゲのねえ噺は落語たぁ言えねえ。最後は『お後がよろしいようで。』と締めるのが粋ってもんだ。"
      end
    end

    def push_block(type)
      @stack.push({ type: type, else_seen: false })
    end

    def current_block
      @stack.last
    end

    def current_block?(type)
      current_block && current_block.fetch(:type) == type
    end

    def in_block?(type)
      @stack.any? { |block| block.fetch(:type) == type }
    end

    def emit(code)
      @out << ("  " * @stack.size) + code
    end

    def emit_dedent(code)
      @out << ("  " * [@stack.size - 1, 0].max) + code
    end

    def teyandee(message)
      raise Teyandee, "てやんでえ！ #{@filename} の #{@line_no} 行目だ。#{message}"
    end
  end
end
