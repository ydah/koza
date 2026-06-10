# frozen_string_literal: true

module Koza
  RUNTIME_PRELUDE = <<~'RUBY'
    $stdin.set_encoding(Encoding::UTF_8)
    $stdout.set_encoding(Encoding::UTF_8)

    $nagaya = {}
    $kobanashi = {}

    def __yobu(name)
      unless $nagaya.key?(name)
        abort "おいおい、『#{name}』なんて野郎はこの長屋にゃ住んじゃいねえぜ。（未定義の変数だ）"
      end

      $nagaya[name]
    end

    def __makoto(value)
      return value != 0 if value.is_a?(Numeric)
      return !value.empty? if value.is_a?(String)

      !!value
    end

    def __kobanashi_yaru(name)
      banashi = $kobanashi[name]
      abort "『#{name}』なんて小噺は聞いたことがねえなあ。（未定義の小噺だ）" unless banashi

      banashi.call
    end

    def __kanji_to_i(value)
      source = value.to_s.tr("０-９", "0-9")
      return nil if source.empty?
      return source.to_i if source.match?(/\A-?[0-9]+\z/)

      digits = {
        "〇" => 0, "零" => 0, "一" => 1, "二" => 2, "三" => 3, "四" => 4,
        "五" => 5, "六" => 6, "七" => 7, "八" => 8, "九" => 9
      }
      units = { "十" => 10, "百" => 100, "千" => 1000 }
      result = 0
      section = 0
      current = nil

      source.each_char do |char|
        if digits.key?(char)
          return nil unless current.nil?

          current = digits.fetch(char)
        elsif units.key?(char)
          section += (current || 1) * units.fetch(char)
          current = nil
        elsif char == "万"
          result += (section + (current || 0)) * 10_000
          section = 0
          current = nil
        else
          return nil
        end
      end

      result + section + (current || 0)
    end
  RUBY
end
