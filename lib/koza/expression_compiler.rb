# frozen_string_literal: true

module Koza
  module ExpressionCompiler
    ADD_OPS = [["足す", "+"], ["引く", "-"]].freeze
    MUL_OPS = [["掛ける", "*"], ["割る", "/"]].freeze

    COND_PATTERNS = [
      [/\A(.+?)が(.+)以上\z/, ">="],
      [/\A(.+?)が(.+)以下\z/, "<="],
      [/\A(.+?)が(.+)より(?:大きい|でかい|でけえ)\z/, ">"],
      [/\A(.+?)が(.+)より(?:小さい|ちいせえ|ちっちぇえ)\z/, "<"],
      [/\A(.+?)が(.+)と(?:同じ|おんなじ)\z/, "=="],
      [/\A(.+?)が(.+)と(?:違う|違げえ)\z/, "!="]
    ].freeze

    private

    def compile_cond(source)
      condition = source.strip

      COND_PATTERNS.each do |pattern, operator|
        match = pattern.match(condition)
        next unless match

        return "((#{compile_expr(match[1])}) #{operator} (#{compile_expr(match[2])}))"
      end

      "__makoto(#{compile_expr(condition)})"
    end

    def compile_expr(source)
      expression = source.strip
      teyandee "空っぽの式たぁ、どういう了見だい。" if expression.empty?

      if expression.start_with?("「") && expression.end_with?("」") && whole_string?(expression)
        return compile_string(expression[1..-2])
      end

      if (match = /\A(.+)を(.+)で割った余り\z/.match(expression))
        return "((#{compile_expr(match[1])}) % (#{compile_expr(match[2])}))"
      end

      [ADD_OPS, MUL_OPS].each do |operators|
        found = find_last_op(expression, operators)
        next unless found

        index, operator, ruby_operator = found
        left = expression[0...index]
        right = expression[(index + operator.length)..]
        return "((#{compile_expr(left)}) #{ruby_operator} (#{compile_expr(right)}))"
      end

      number = Koza.kanji_to_i(expression)
      return number.to_s unless number.nil?

      "__yobu(#{expression.inspect})"
    end

    def find_last_op(expression, operators)
      depth = 0
      found = nil
      index = 0

      while index < expression.length
        case expression[index]
        when "「"
          depth += 1
        when "」"
          depth -= 1
        else
          if depth.zero?
            operators.each do |operator, ruby_operator|
              found = [index, operator, ruby_operator] if expression[index, operator.length] == operator
            end
          end
        end

        index += 1
      end

      found
    end

    def whole_string?(expression)
      depth = 0

      expression.each_char.with_index do |char, index|
        depth += 1 if char == "「"
        depth -= 1 if char == "」"
        return false if depth.zero? && index < expression.length - 1
      end

      depth.zero?
    end

    def compile_string(inner)
      ruby = +'"'
      rest = inner.dup

      until rest.empty?
        if (match = /\A《(.+?)》/.match(rest))
          ruby << '#{__yobu(' << match[1].strip.inspect << ")}"
          rest = match.post_match
        else
          ruby << escape_char(rest[0])
          rest = rest[1..]
        end
      end

      ruby << '"'
    end

    def escape_char(char)
      case char
      when '"' then '\"'
      when "\\" then "\\\\"
      when "#" then '\#'
      else char
      end
    end
  end
end
