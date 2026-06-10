# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/koza"

class CompilerTest < Minitest::Test
  def test_examples_compile
    Dir[File.expand_path("../examples/*.seki", __dir__)].each do |path|
      assert_includes compile(File.read(path, encoding: "UTF-8"), File.basename(path)), "$nagaya = {}"
    end
  end

  def test_compiles_string_output
    ruby = compile(<<~RAKUGO)
      えー、毎度ばかばかしいお笑いを一席。
      「こんちは、世界の旦那！」とまくしたてる。
      お後がよろしいようで。
    RAKUGO

    assert_includes ruby, 'puts "こんちは、世界の旦那！"'
  end

  def test_rejects_missing_makura
    error = assert_raises(Koza::Teyandee) do
      compile("「こんちは」とまくしたてる。\nお後がよろしいようで。\n")
    end

    assert_includes error.message, "まくらも振らず"
  end

  def test_rejects_statement_after_sage
    error = assert_raises(Koza::Teyandee) do
      compile(<<~RAKUGO)
        えー、毎度ばかばかしいお笑いを一席。
        お後がよろしいようで。
        「まだ喋る」とまくしたてる。
      RAKUGO
    end

    assert_includes error.message, "締めたあと"
  end

  def test_rejects_duplicate_else
    error = assert_raises(Koza::Teyandee) do
      compile(<<~RAKUGO)
        えー、毎度ばかばかしいお笑いを一席。
        もし 一が一と同じなら、こうなる。
          「本筋」とまくしたてる。
        そうじゃなけりゃ、こうなる。
          「脇道」とまくしたてる。
        そうじゃなけりゃ、こうなる。
          「余計」とまくしたてる。
        これでおしまい。
        お後がよろしいようで。
      RAKUGO
    end

    assert_includes error.message, "二度"
  end

  def test_kanji_number
    assert_equal 0, Koza.kanji_to_i("零")
    assert_equal 1234, Koza.kanji_to_i("千二百三十四")
    assert_equal 12_345, Koza.kanji_to_i("一万二千三百四十五")
    assert_equal 42, Koza.kanji_to_i("４２")
    assert_nil Koza.kanji_to_i("")
    assert_nil Koza.kanji_to_i("いろは")
  end

  private

  def compile(source, filename = "(test)")
    Koza::Compiler.new(source, filename: filename).compile
  end
end
