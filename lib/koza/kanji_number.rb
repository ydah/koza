# frozen_string_literal: true

module Koza
  class KanjiNumber
    DIGITS = {
      "〇" => 0, "零" => 0, "一" => 1, "二" => 2, "三" => 3, "四" => 4,
      "五" => 5, "六" => 6, "七" => 7, "八" => 8, "九" => 9
    }.freeze

    UNITS = { "十" => 10, "百" => 100, "千" => 1000 }.freeze

    def self.parse(value)
      source = value.to_s.tr("０-９", "0-9")
      return nil if source.empty?
      return source.to_i if source.match?(/\A-?[0-9]+\z/)

      result = 0
      section = 0
      current = nil

      source.each_char do |char|
        if DIGITS.key?(char)
          return nil unless current.nil?

          current = DIGITS.fetch(char)
        elsif UNITS.key?(char)
          section += (current || 1) * UNITS.fetch(char)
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
  end

  def self.kanji_to_i(value)
    KanjiNumber.parse(value)
  end
end
