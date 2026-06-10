# frozen_string_literal: true

module Koza
  module StatementCompiler
    OPERATION_PHRASES = { "足し" => "+", "引い" => "-", "掛け" => "*", "割っ" => "/" }.freeze

    private

    def compile_statement(line)
      case line
      when /\Aお後がよろしいようで\z/
        close_story
      when /\Aもし(.+)なら、?こうなる\z/
        open_if(Regexp.last_match(1))
      when /\Aそう(?:じゃ|で)なけりゃ、?こうなる\z/
        open_else
      when /\A(.+)の数だけ、?繰り返すんだ\z/
        open_times_loop(Regexp.last_match(1))
      when /\A(.+)の間、?繰り返すんだ\z/
        open_while_loop(Regexp.last_match(1))
      when /\Aこれでおしまい\z/
        close_block
      when /\A「(.+)」という小噺、?(?:始まり始まり|はじまりはじまり)\z/
        open_kobanashi(Regexp.last_match(1))
      when /\A小噺はこれ(?:ぎり|きり)\z/
        close_kobanashi
      when /\A「(.+)」という小噺を(?:やる|演る|ひとつ)\z/
        emit "__kobanashi_yaru(#{Regexp.last_match(1).inspect})"
      when /\A「(.*)」と(?:まくしたてる|言う|啖呵を切る|呟く)\z/
        emit "puts #{compile_string(Regexp.last_match(1))}"
      when /\Aお客さんに聞いて、?(.+?)(?:てえの|ってえの|っての)をもらう\z/
        read_input(Regexp.last_match(1))
      when /\A(.+?)(?:に|から)(.+)を(足し|引い|掛け|割っ)て、(.+?)(?:てえの|ってえの|っての)ができあがり\z/
        assign_operation(Regexp.last_match)
      when /\A(.+?)(?:てえの|ってえの|っての)は(.+?)(?:でございます|でござんす|でげす|だ)\z/
        assign_value(Regexp.last_match(1), Regexp.last_match(2))
      when /\A(.+)を(?:見せる|披露する|高く掲げる)\z/
        emit "puts(#{compile_expr(Regexp.last_match(1))})"
      when /\Aちょいと(?:一服|間を置く|間をとる)\z/
        emit "sleep 1"
      else
        teyandee "『#{line}』ってのは、あっしにゃとんと符牒がわかりませんや。（構文エラーだ）"
      end
    end

    def close_story
      unless @stack.empty?
        teyandee "噺の途中で締めるんじゃねえや。先に『これでおしまい。』で風呂敷を畳んどくれ。"
      end

      @sage = true
    end

    def open_if(condition)
      emit "if #{compile_cond(condition)}"
      push_block(:if)
    end

    def open_else
      unless current_block?(:if)
        teyandee "『もし〜なら』も言ってねえのに『そうじゃなけりゃ』たぁ、話が見えねえぜ。"
      end

      if current_block.fetch(:else_seen)
        teyandee "『そうじゃなけりゃ』を二度も重ねちゃ、どっちへ転ぶ噺かわかりゃしねえ。"
      end

      current_block[:else_seen] = true
      emit_dedent "else"
    end

    def open_times_loop(count)
      emit "(#{compile_expr(count)}).to_i.times do"
      push_block(:loop)
    end

    def open_while_loop(condition)
      emit "while #{compile_cond(condition)}"
      push_block(:loop)
    end

    def close_block
      if @stack.empty? || current_block?(:kobanashi)
        teyandee "畳む風呂敷もねえのに『これでおしまい』たぁ、気が早えや。"
      end

      @stack.pop
      emit "end"
    end

    def open_kobanashi(name)
      teyandee "小噺の中で小噺を始めるんじゃねえ。入れ子は野暮だ。" if in_block?(:kobanashi)

      emit "$kobanashi[#{name.inspect}] = lambda do"
      push_block(:kobanashi)
    end

    def close_kobanashi
      teyandee "始めてもいねえ小噺を終えようってのかい。" unless current_block?(:kobanashi)

      @stack.pop
      emit "end"
    end

    def read_input(name)
      emit "print '＞ '"
      emit "__koe = $stdin.gets.to_s.strip"
      emit "$nagaya[#{name.strip.inspect}] = (__n = __kanji_to_i(__koe)) ? __n : __koe"
    end

    def assign_operation(match)
      left, right, phrase, destination = match[1], match[2], match[3], match[4]
      operator = OPERATION_PHRASES.fetch(phrase)
      emit "$nagaya[#{destination.strip.inspect}] = (#{compile_expr(left)}) #{operator} (#{compile_expr(right)})"
    end

    def assign_value(name, value)
      emit "$nagaya[#{name.strip.inspect}] = #{compile_expr(value)}"
    end
  end
end
