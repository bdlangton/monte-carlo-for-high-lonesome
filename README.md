# Monte Carlo simulation for the High Lonesome 100

Run simulations to calculate your odds of getting into the lottery. See my
[Hardrock](https://github.com/bdlangton/monte-carlo-for-hardrock),
[Western States](https://github.com/bdlangton/monte-carlo-for-western-states),
[Bear](https://github.com/bdlangton/monte-carlo-for-bear) and
[Crazy Mtn](https://github.com/bdlangton/monte-carlo-for-crazy-mtn) simulations.

## Running simulations

You can run simulations by invoking `main.rb` and it'll prompt you for how many
simulations to run, which pool (men or women) to simulate, and whether to
include the chance of landing on the waitlist in the odds. Then it will
output the average number of people selected per category as well as the odds
for each category.

```ruby
ruby main.rb
```

To skip the prompts you can provide some or all of the parameters: year,
simulations, pool (m/w, blank for both), and waitlist (y/n).

```ruby
ruby main.rb 2027 1000 w y
```

You could also start up `irb` and run it that way:

```ruby
load 'monte_carlo.rb'
men, women = MonteCarlo.for_year(<year>, <num-of-simulations>, <include-waitlist-boolean>)
women.run_simulations
women.calculate_odds
```

## Entrants

Entrant counts are hardcoded in JSON files in the `years` folder, so make sure
those are updated before running simulations.
