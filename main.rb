#!/usr/bin/env ruby

require './monte_carlo.rb'

if ARGV.length >= 1
  year = ARGV[0].to_i
else
  puts "Enter year (default: current year + 1)"
  year = $stdin.gets.chomp.to_i
end

current_year = Time.now.year
year = current_year + 1 if year.zero? || year > current_year
year = 2023 if year <= 2023

if ARGV.length >= 2
  simulations = ARGV[1].to_i
else
  puts "Enter number of simulations (default: 1_000, max: 10_000)"
  simulations = $stdin.gets.chomp.to_i
end

simulations = 1000 if simulations.zero? || simulations > 10000
simulations = 1 if simulations <= 0

POOLS = { "m" => "men", "w" => "women" }

if ARGV.length >= 3
  pool = ARGV[2].downcase
else
  puts "Which pool? m/w (default: both)"
  pool = $stdin.gets.chomp.downcase
end

pools = POOLS.key?(pool) ? [POOLS[pool]] : POOLS.values

if ARGV.length >= 4
  waitlist = ARGV[3].downcase == "y"
else
  puts "Include waitlist in the odds? y/n"
  waitlist = $stdin.gets.chomp.downcase == "y"
end

start = Time.now.to_i

begin
  simulators = MonteCarlo.for_year(year, simulations, waitlist).select { |mc| pools.include?(mc.name) }
rescue StandardError => e
  puts e.message
  return
end

simulators.each do |mc|
  mc.run_simulations
  mc.calculate_odds

  puts "\nAverage selections (#{mc.name}):"
  pp mc.averages

  puts "\nOdds (#{mc.name}):"
  pp mc.odds
end

finish = Time.now.to_i
puts "\nSeconds taken: #{finish - start}"
