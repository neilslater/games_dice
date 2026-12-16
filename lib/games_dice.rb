# frozen_string_literal: true

require 'games_dice/version'
require 'games_dice/constants'
require 'games_dice/die'
require 'games_dice/die_result'
require 'games_dice/reroll_rule'
require 'games_dice/map_rule'
require 'games_dice/recipe_cache'
require 'games_dice/probability_budget'
require 'games_dice/complex_die'
require 'games_dice/bunch'
require 'games_dice/dice'
require 'games_dice/parser'
require 'games_dice/games_dice'
require 'games_dice/marshal'

# GamesDice is a library for simulating dice combinations used in dice and board games.
module GamesDice
  # Creates an instance of GamesDice::Dice from a string description.
  # @param [String] dice_description Dice notation, such as 'd6', '2d8 + d6' or '5d10k2'.
  #   An omitted count before 'd' means one die.
  # @param [#rand] prng Optional random number generator, default is to use Ruby's built-in #rand()
  # @return [GamesDice::Dice] A new dice object.
  # @raise [GamesDice::ParseError] For invalid notation or input encoding.
  #   Constructor validation and custom coercion exceptions propagate unchanged.
  #
  def self.create(dice_description, prng = nil)
    parsed = parser.parse(dice_description)
    parsed[:bunches].each { |bunch| bunch.merge!(prng: prng) } if prng
    GamesDice::Dice.new(parsed[:bunches], parsed[:offset])
  end

  # Returns the shared parser used by {.create}.
  # @return [GamesDice::Parser] Lazily constructed dice-notation parser.
  def self.parser
    @parser ||= GamesDice::Parser.new
  end
end
