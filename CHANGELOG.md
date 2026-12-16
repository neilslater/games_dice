# GamesDice Changelog

## 0.7.0 ( 16 December 2026 )

* Allow a count of one to be omitted before `d` in any dice term. For example,
  `d6` means `1d6` and `2d8 + d6` means `2d8 + 1d6`.
* Replace the runtime Parslet parser with a direct Ruby scanner, reducing parsing overhead
  for one-shot text rolls without caching definitions. The scanner migration itself
  preserved the existing notation.
* **Breaking parser error API change:** raise `GamesDice::ParseError < GamesDice::Error`
  for invalid notation and input encoding. Report zero-based byte offsets in the original
  input; preserve encoding exceptions as causes and propagate custom coercion/constructor errors.
  Parslet exception classes, failure trees and inherited grammar/combinator methods are removed.
* Retain Parslet and the old parser in development-only comparison infrastructure. Exclude
  research and tests from the gem; keep the production gem free of a Parslet dependency.

## 0.6.0 ( 14 October 2026 )

* Fix native repetition termination, keeper allocation leaks, and exception cleanup. Validate
  finite probabilities and check integer endpoints and distribution spans before allocation.
* Fix bounds with negative multipliers, reject nonpositive keeper counts, and make explanations
  reflect weighted results and the actual mapped keepers.
* Bound aggregate probability truncation error by `1e-10` before floating-point roundoff, use
  cheap exact shortcuts, and raise `GamesDice::ProbabilityLimitError` for unsupported work.
  Bounds return safe enclosing intervals when cheaply provable, otherwise they also raise.
* Cache combined probabilities and invalidate derived state when exposed recipe arrays or
  mapping labels change. Previous results and explanations clear until the next roll.
* Clarify that shorthand replacement rerolls use the existing default limit of 1000.
* **Breaking serialization change:** remove the legacy `Probabilities._load` protocol and support
  paired Marshal dump/load round trips. Previously serialized probabilities, including those
  cached in dice, may no longer load. Recompute from recipes, or export hashes with the previous
  version and reconstruct using `Probabilities.from_h`.
* Standardise development linting on `ncs_rubocop_conf` v0.2.0 with its base, Rake, RSpec, and native-extension profiles.
* Refactor the test suite to meet the shared policy without reducing its assertions or coverage.

## 0.5.0 ( 22 July 2026 )

 * Add support and CI coverage for Ruby 4.0.
 * Add dependency auditing and native extension lint, sanitizer, and coverage checks to CI.
 * Modernise native probability object memory management using Ruby's typed data API.
 * Expand probability specifications to cover native extension edge cases.

## 0.4.2 ( 19 July 2026 )

 * Require MRI Ruby 3.3 or later and test against Ruby 3.3 and 3.4.
 * Update development and runtime dependencies.
 * Replace Travis CI with GitHub Actions.
 * Modernise the RSpec suite and RuboCop configuration.
 * Correct and clarify README documentation.

## 0.4.1

 * Tidy up documentation and address some Rubocop offences.

## 0.4.0 ( 19 September 2021 )

 * Dropping support for older Ruby versions (< 2.6)
 * Native extensions are no longer optional, to reduce maintenance overhead. Effectively dropping support for JRuby.
 * Tidy up code for maintainability (Rubocop and RSpec)

## 0.3.11 ( 26 May 2014 )

 * Bugfix. Actually use custom PRNG passed to GamesDice.create or GamesDice::Bunch.new
 * Dropping support for Ruby 1.8.* versions (it may still work if you restrict parslet version)

## 0.3.10 ( 29 July 2013 )

 * Non-functional changes to improve code quality metrics on CodeClimate
 * Altered specs to improve accuracy of coverage metrics on Coveralls

## 0.3.9  ( 23 July 2013 )

 * New methods for inspecting and iterating over potential values in GamesDice::Die
 * Code metric integration and badges for github
 * Non-functional changes to improve code quality metrics on CodeClimate

## 0.3.7  ( 17 July 2013 )

 * Compatibility between pure Ruby and native extension code when handling bad method params
 * Added this changelog to documentation

## 0.3.6  ( 15 July 2013 )

 * Extension building skipped, with fallback to pure Ruby, for JRuby compatibility

## 0.3.5  ( 14 July 2013 )

 * Adjust C code to avoid warnings about C90 compatibility (warnings seen on Travis)
 * Note MIT license in gemspec
 * Add class method GamesDice::Probabilities.implemented_in

## 0.3.3  ( 11 July 2013 )

 * Standardised code for Ruby 1.8.7 compatibility in GamesDice::Probabilities
 * Bug fix for probability calculations where distributions are added with mulipliers e.g. '2d6 - 1d8'

## 0.3.2  ( 10 July 2013 )

 * Bug fix for Ruby 1.8.7 compatibility in GamesDice::Probabilities

## 0.3.1  ( 10 July 2013 )

 * Bug fix for Ruby 1.8.7 compatibility in GamesDice::Probabilities

## 0.3.0  ( 10 July 2013 )

 * Implemented GamesDice::Probabilities as native extension

## 0.2.4  ( 18 June 2013 )

 * Minor speed improvements to GamesDice::Probabilities

## 0.2.3  ( 12 June 2013 )

 * More YARD documentation

## 0.2.2  ( 10 June 2013 )

 * Extended YARD documentation

## 0.2.1  ( 5 June 2013 )

 * Started basic YARD documentation

## 0.2.0  ( 30 May 2013 )

 * First version with a complete feature set
