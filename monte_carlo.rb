require 'json'

class MonteCarlo
  attr_reader :name
  attr_reader :entrants
  attr_reader :selected_entrants
  attr_reader :averages
  attr_reader :odds

  def self.for_year(year, simulations = 1000, waitlist = true)
    pools = JSON.parse(File.read("years/#{year.to_i}.json"))["pools"]
    pools.map { |name, pool| new(name, pool, simulations, waitlist) }
  end

  def initialize(name, pool, simulations = 1000, waitlist = true)
    @name = name
    @simulations = simulations.to_i
    @waitlist = !!waitlist

    @entrants = pool["entrants"]
    @total_picks = pool["total_picks"]
    @total_picks += pool["waitlist"] || 0 if @waitlist

    @draw_pool = @entrants.flat_map { |ticket_count, num| [ticket_count] * num }

    # Stores sum of all selected entrants for all simulations
    @selected_entrants = new_entrants_list
  end

  def run_simulations
    num_tickets = @entrants.sum { |ticket_count, num| tickets(ticket_count) * num }.round(2)
    puts "\nRunning #{@simulations} simulations for #{@name} with waitlist#{@waitlist ? '' : ' not'} included"
    puts "\nEntrant Data: #{@draw_pool.size} entrants and #{num_tickets} tickets for #{@total_picks} spots"

    @simulations.times do
      draw_order.first(@total_picks).each { |ticket_count| @selected_entrants[ticket_count] += 1 }
    end
  end

  def calculate_odds
    calculate_averages

    @odds = {}
    @entrants.each do |key, val|
      @odds[key] = (100 * @averages[key] / val).round(2)
    end

    @odds
  end

  private

  def tickets(ticket_count)
    ticket_count.to_f
  end

  # Weighted random order without replacement (Efraimidis-Spirakis): each
  # entrant's chance of being drawn next is proportional to their tickets.
  def draw_order
    @draw_pool.sort_by { |ticket_count| -(rand**(1.0 / tickets(ticket_count))) }
  end

  def calculate_averages
    @averages = new_entrants_list(true)

    @selected_entrants.each do |key, val|
      @averages[key] = val.to_f / @simulations
    end

    @averages
  end

  def new_entrants_list(as_double = false)
    entrants_list = {}
    @entrants.each do |key, _|
      entrants_list[key] = as_double ? 0.0 : 0
    end
    entrants_list
  end
end
