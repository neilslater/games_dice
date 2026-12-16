# GamesDice

A library for simulating dice. Use it to construct dice-rolling systems used in role-playing and board games.

## Description

GamesDice can emulate a variety of rules-driven dice systems that are used to generate integer results
within a game.

The main features of GamesDice are:

 * Uses string dice descriptions, the basics of which are familiar to many game players e.g. '2d6 + 3'
 * Supports some common features of dice systems:
   * Re-rolls that replace or modify the previous roll
   * Counting number of "successes" from a set of dice
   * Keeping the best, or worst, results from a set of dice
 * Can explain how a result was achieved in terms of the individual die rolls
 * Can calculate probabilities and expected values

There are no game mechanics implemented in GamesDice, such as the chance to hit in a fantasy combat
game. There is no support for player interaction within a roll, such as player choice on whether or
not to re-roll a specific die within a combined set. These things are of course possible if you use the
gem as-is, and add them as features within your project code.

## Supported Ruby Versions

GamesDice 0.6.0 supports MRI Ruby 3.3, 3.4, and 4.0. It uses a native extension and does not support JRuby.

GamesDice 0.4.0 and 0.4.1 support MRI Ruby 2.6 and later. Versions before 0.4.0 also provide a
pure-Ruby implementation of the probability calculations and can be used with JRuby.

## Installation

Add this line to your application's Gemfile:

    gem 'games_dice'

And then execute:

    $ bundle

Or install it yourself as:

    $ gem install games_dice

## Usage

    require 'games_dice'

    dice = GamesDice.create '4d6+3'
    dice.roll  #  => 17 (e.g.)

## Library API

Although you can refer to the documentation for the contained classes, and use it if needed to
build some exotic dice systems, all you need to know to access the core features is described
here.

### GamesDice factory method

#### GamesDice.create

    dice = GamesDice.create dice_description, prng

Converts a string such as '3d6+6' into a GamesDice::Dice object

Parameters:

 * `dice_description` is a string such as `3d6` or `2d4-1`. See String Dice Descriptions below for possibilities.
 * `prng` is optional. If provided, it must respond to `rand(integer)` in the same way as Ruby's built-in `rand` method.

Returns a GamesDice::Dice object. For a one-shot roll you can work directly with the text:

```ruby
result = GamesDice.create('2d20k1+5').roll
```

Each call creates an independent dice set. Reusing a dice set still avoids parsing and construction
for repeated rolls, and preserves cached probability calculations.

#### Parsing errors and migration from Parslet

Invalid notation raises `GamesDice::ParseError`, a subclass of `GamesDice::Error < StandardError`:

```ruby
begin
  GamesDice.create('  1d6junk')
rescue GamesDice::ParseError => error
  puts error.message
  puts error.byte_offset # => 5
end
```

`byte_offset` is zero-based and refers to the original input, including leading whitespace.
Malformed modifiers point to their start; repeated keepers point to the end of the duplicate
modifier. Invalid or unsupported input encodings report offset zero for the whole input and retain
the underlying exception as `cause`. Error messages are readable diagnostics; their exact wording
is not a compatibility guarantee.

Replace rescues of `Parslet::ParseFailed` with `GamesDice::ParseError`. The parser no longer inherits
from Parslet, exposes its grammar/combinator methods, or supplies `parse_failure_cause`/`ascii_tree`.
`GamesDice.parser.parse(text)` still returns constructor data with `:bunches` and `:offset`.

Constructor validation remains separate: for example, `0d6` parses but `GamesDice.create('0d6')`
raises `ArgumentError`. Exceptions from custom `to_s` methods also propagate unchanged.
Existing probability and constructor errors have not been moved under `GamesDice::Error`.

### GamesDice::Dice instance methods

Example results given for '3d6'. Unless noted, methods do not take any parameters.

#### dice.roll

Simulates rolling the dice as they were described in the constructor, and keeps a record of how the
simulation result was achieved.

    dice.roll        # => 12

#### dice.result

Returns the value from the last call to roll. This will be nil if no roll has been made yet.

    dice.result      # => nil
    dice.roll
    dice.result      # => 12

#### dice.explain_result

Returns a string that attempts to show how the result from the last call to roll was composed
from individual results. This will be nil if no roll has been made yet.

    dice.explain_result    # => nil
    dice.roll              # => 12
    dice.explain_result    # => "3d6: 4 + 2 + 6 = 12"

The exact format is the subject of refinement in future versions of the gem.

#### dice.max

Returns the maximum possible value from a roll of the dice. Dice with the possibility of rolling
progressively higher and higher values will return an arbitrary high value.

    dice.max         # => 18

#### dice.min

Returns the minimum possible value from a roll of the dice. Dice with the possibility of rolling
progressively lower and lower values will return an arbitrary low value.

    dice.min         # => 3

#### dice.minmax

Convenience method, returns an array [ dice.min, dice.max ]

    dice.minmax      # => [3,18]

#### dice.probabilities

Calculates probability distribution for the dice.

Returns a GamesDice::Probabilities object that describes the probability distribution.

    probabilities = dice.probabilities

Note that some distributions, involving keeping a number best or worst results, can take
significant time to calculate. If the theoretical distribution would contain a large number
of very low probabilities due to a possibility of large numbers re-rolls, then the
calculation may omit unfinished branches within the aggregate `1e-10` truncation bound described below,
or raise `GamesDice::ProbabilityLimitError` when its limits prevent that guarantee.

### GamesDice::Probabilities instance methods

#### probabilities.to_h

Returns a hash representation of the probability distribution. Each key is a possible result
from rolling the dice (an Integer), and the associated value is the probability of a roll
returning that result (a Float, between 0.0 and 1.0 inclusive).

    distribution = probabilities.to_h
    distribution[3]           # => 0.0046296296296

#### probabilities.max

Returns maximum result in the probability distribution. This may not be the theoretical maximum
possible on the dice, if for example the dice can roll open-ended high results.

    probabilities.max         # => 18

#### probabilities.min

Returns minimum result in the probability distribution. This may not be the theoretical minimum
possible on the dice, if for example the dice can roll open-ended low results.

    probabilities.min         # => 3

#### probabilities.p_eql( n )

Returns the probability of a result equal to the integer n.

    probabilities.p_eql( 3 )  # => 0.004629629629
    probabilities.p_eql( 2 )  # => 0.0

Very unlikely sequences of rerolls may be left out to keep calculation time reasonable.
This changes the probability of any result, or range of results, by at most `1e-10`
(one in ten billion), in addition to normal floating-point rounding. This limit applies
to all the dice together, including when keeping only the highest or lowest rolls.

GamesDice limits the amount of work spent calculating probabilities. If it cannot achieve
the accuracy described above within those limits, it raises `GamesDice::ProbabilityLimitError`.
These calculation limits do not change how the dice are rolled.

For complex dice, `dice.min` and `dice.max` may describe a wider range than can actually
be rolled. Every roll will fall within that range, but its endpoints may not be possible
results. These methods also raise `GamesDice::ProbabilityLimitError` if they cannot find
suitable bounds within the calculation limits.

#### probabilities.p_gt( n )

Returns the probability of a result greater than the integer n.

    probabilities.p_gt( 17 )  # => 0.004629629629
    probabilities.p_gt( 2 )   # => 1.0

#### probabilities.p_ge( n )

Returns the probability of a result greater than or equal to the integer n.

    probabilities.p_ge( 17 )  # => 0.0185185185185
    probabilities.p_ge( 3 )   # => 1.0

#### probabilities.p_le( n )

Returns the probability of a result less than or equal to the integer n.

    probabilities.p_le( 17 )  # => 0.9953703703703
    probabilities.p_le( 3 )   # => 0.0046296296296

#### probabilities.p_lt( n )

Returns the probability of a result less than the integer n.

    probabilities.p_lt( 17 )  # => 0.9814814814814
    probabilities.p_lt( 3 )   # => 0.0

#### probabilities.expected

Returns the mean result, weighted by the probability of each value.

    probabilities.expected  # => 10.5 (mean of the returned distribution)

If very unlikely reroll sequences were left out, this mean is also an approximation.
Rare but unusually high or low results can affect the mean more than their small
probabilities might suggest, so the `1e-10` accuracy limit for probabilities does
not apply to the mean.

## Changing dice rules

You can change existing dice by editing their bunches, multipliers, reroll rules or mapping
rules. GamesDice recalculates affected probabilities and minimum/maximum values when next
needed. Previous results and explanations are cleared until you roll again.

Each entry in `dice.bunches` has a matching entry in `dice.bunch_multipliers`. If you add,
remove or reorder bunches, make the corresponding change to their multipliers before
using the dice.

If you supply custom rule callbacks, keep their behavior unchanged while the rules are
in use. Replace the rule object when changing its behavior, and do not change dice rules
from inside a callback.

## Saving and loading dice

Breaking change in 0.6.0: legacy serialized `GamesDice::Probabilities` objects requiring the old
`_load` protocol are no longer supported. This also affects serialized dice containing such
cached probabilities. New objects support Marshal dump/load round trips. Recompute persisted
distributions from their recipes, or export hashes using the previous version and reconstruct
with `Probabilities.from_h`. Only deserialize trusted data.

## String Dice Descriptions

Both `1d6` and `d6` describe a single six-sided die.

The number before the lowercase `d` tells you how many dice to roll and add together.
If you omit it, GamesDice rolls one die. The number after the `d` gives the number
of sides on each die and is required. Spaces are allowed around the description,
but keep the numbers and `d` together without spaces.

You can add and subtract integers and groups of dice, with optional spaces around
the signs. You can omit a count of one anywhere in the expression, so `2d8 + d6`
means the same as `2d8 + 1d6`.

    d6 + 3
    2d8 + d6
    1d100 + 1d20 - 5

That is the limit of combining dice and constants though, no multiplications, or bracketed constructs
like "(1d8)d8" - you can still use games_dice to help simulate these, but you will need to add your own
code to do so.

### Die Modifiers

After the number of sides, you may add one or more modifiers, that affect all of the dice in that
"NdX" group. A die modifier can be a single character, e.g.

    1d10x

A die modifier can also be a single letter plus an integer value, e.g.

    1d6r1

You can add comma-separated parameters to a modifier by using a ":" (colon) character after the
modifier letter, and a "." (full stop) to signify the end of the parameters. What parameters are
accepted, and what they mean, depends on the modifier:

    5d10r:>8,add.

You can use more than one modifier. Modifiers should be separated by a "." (full stop) character, although
this is optional if you use modifiers without parameters:

    5d10r:10,add.k2
    5d10xk2
    5d10x.k2

are all equivalent.

#### Rerolls

You can specify that dice rolling certain values should be re-rolled, and how that re-roll should be
interpreted.

The simple form specifies a low value that will automatically trigger a re-roll and replace:

    1d6r1

When rolled, this die will score from 1 to 6. If it rolls a 1, it will roll again automatically
and use that result instead, repeating while it rolls 1, up to the default limit of 1000 rerolls.
Use `1d6r:1,replace,1.` for exactly one replacement attempt.

The full version of this modifier, allows you to specify from 1 to 3 parameters:

    1d10r:[VALUE_COMPARISON],[REROLL_TYPE],[LIMIT].

Where:

 * VALUE_COMPARISON is one of `>`, `>=`, `==` (default), `<=`, or `<`, plus an integer that determines when the reroll occurs
 * REROLL_TYPE is one of
  * replace (default) - use the new value in place of existing value for the die
  * add - add result of reroll to running total, and ignore any subtract rules
  * subtract - subtract result of reroll from running total, and reverse sense of any further add results
  * use_best - use the new value if it is higher than the existing value
  * use_worst - use the new value if it is lower than the existing value
 * LIMIT is an integer that sets the maximum number of times that the rule can be triggered, the default is 1000

Examples:

    1d6r:1.                # Same as "1d6r1"
    1d10r:10,replace,1.    # Roll a 10-sided die, re-roll a result of 10 and take the value of the second roll
    1d20r:<=10,use_best,1. # Roll a 20-sided die, re-roll a result if 10 or lower, and use best result

#### Maps

You can specify that the value shown on each die is converted to some other set of values. If
you add at least one map modifier, all unmapped values will map to 0 by default.

The simple form specifies a value above which the result is considered to be 1, as in "one success":

    3d10m6

When rolled, this will score from 0 to 3 - the number of the ten-sided dice that scored 6 or higher.

The full version of this modifier, allows you to specify from 1 to 3 parameters:

    3d10m:[VALUE_COMPARISON],[MAP_VALUE],[DESCRIPTION].

Where:

 * VALUE_COMPARISON is one of `>`, `>=` (default), `==`, `<=`, or `<`, plus an integer that determines when the map occurs
 * MAP_VALUE is an integer that will be used in place of a result from a die, default value is 1
  * maps are tested in order that they are declared, and first one that matches is applied
  * when at least one map has been defined, all unmapped values default to 0
 * DESCRIPTION is a word or character to use to denote the map in any explanation

Examples:

    9d6x.m:10.                 # Roll 9 six-sided "exploding" dice, and count 1 for any result of 10 or more
    9d6x.m:10,1,S.             # Same as above, but with each success marked with "S" in the explanation
    5d10m:>=6,1,S.m:==1,-1,F.  # Roll 5 ten-sided dice, count 1 for any result of 6 or more, or -1 for any result of 1

#### Keepers

You can specify that only a sub-set of highest or lowest dice values will contribute to the final
total.

The simple form indicates the number of highest value dice to keep.

    5d10k2

When rolled, this will score from 2 to 20 - the sum of the two highest scoring ten-sided dice, out of
five.

The full version of this modifier, allows you to specify from 1 to 2 parameters:

    5d10k:[KEEP_NUM],[KEEP_TYPE].

Where:

 * KEEP_NUM is an integer specifying the number of dice to keep.
 * KEEP_TYPE is one of
  * best   - keep highest values and add them together
  * worst  - keep lowest values and add them together

Examples:

    4d6k:3.r:1,replace,1.      # Roll 4 six-sided dice, re-roll any 1s, and keep best 3.
    2d20k:1,worst.             # Roll 2 twenty-sided dice, return lowest of the two results.

#### Combinations

 * When there are many modifiers, they are applied in strict order:
  * First by type: re-rolls, maps, keepers
  * Then according to the order they were specified
 * A maximum of one re-roll modifier, and one map modifier are applied to each individual die rolled
 * Only one keepers modifier is applied per dice type. Specifying a second one will cause an error

#### Aliases

Some combinations of modifiers crop up in well-known games, and have been allocated single-character
short codes.

This is an alias for "exploding" dice:

    5d10x    # Same as '5d10r:10,add.'

When rolled, this will score from 5 to theoretically any higher number, as results of 10 on any
die mean that die rolls again and the result is added on.

## Contributing

1. Fork it
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create new Pull Request

I am always interested to receive information about dice rolling schemes that this library could or
should include in its repertoire.
