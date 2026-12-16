# frozen_string_literal: true

require 'games_dice/parser'

module GamesDiceParserResearch
  # Compares values and rejection while allowing the agreed error-class differences.
  module Comparison
    module_function

    # Only the historical reference needs explicit counts when testing production.
    def explicit_counts(input)
      return input unless input.is_a?(String) && input.encoding.ascii_compatible? && input.valid_encoding?

      input.gsub(/(?:\A[\s\0]*|[+-]\s*)(?=d[0-9])/) { |prefix| "#{prefix}1" }
    end

    def outcome(parser, input)
      [:accepted, parser.parse(input)]
    rescue Parslet::ParseFailed, ParseError, GamesDice::ParseError, ArgumentError, Encoding::CompatibilityError
      [:rejected]
    rescue RuntimeError => e
      raise unless e.message == 'Cannot set keepers for a bunch twice'

      [:rejected]
    end
  end
end
