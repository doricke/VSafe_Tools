
################################################################################
# Author::      Darrell O. Ricke, Ph.D.  (mailto: doricke@molecularbioinsights.com)
# Copyright::   Copyright (C) 2026 Darrell O. Ricke, Ph.D., Molecular BioInsights
# License::     GNU GPL license:  http://www.gnu.org/licenses/gpl.html
# Contact::     Molecular BioInsights, 37 Pilgrim Dr., MA 01890
#
#    This program is free software: you can redistribute it and/or modify
#    it under the terms of the GNU General Public License as published by
#    the Free Software Foundation, either version 3 of the License, or
#    (at your option) any later version.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program.  If not, see <http://www.gnu.org/licenses/>.
################################################################################

require './input_file'

################################################################################
class VsafeSlice

################################################################################
def load_vaccinations( data )
  # in_file = InputFile.new( "consolidated_vaccinations.csv" )
  in_file = InputFile.new( "elderly_vaccinations.csv" )
  in_file.open_file
  line = in_file.next_line
  while ! in_file.is_end_of_file?
    line = in_file.next_line
    if ! line.nil? && line.length > 0
      tokens = line.chomp.split( "," )
      age_at_vax = tokens[8]
      if ! age_at_vax.nil? && age_at_vax == "66+"
        registrant = tokens[0]
        manufacturer = tokens[1]
        dose = tokens[2].to_i
        vax_date = tokens[3]
        is_coadmin = tokens[4]
        coadmin = tokens[5]
        # vax_record = { :manufacturer => manufacturer, :dose => dose, :vax_date => vax_date, 
        #                :coadmin => coadmin, :age_vax => age_at_vax }
        vax_record = { :manufacturer => manufacturer }
        data[ registrant ] = {} if data[ registrant ].nil?
        data[ registrant ][ dose ] = vax_record
        # puts "#{registrant}\t#{manufacturer}\t#{dose}"
      end  # if
    end  # if
  end  # while
  return data 
end  # load_vaccinations

################################################################################
def is_symptom( token )
  return nil if token.nil? || token.size < 1
  return true if (token == "Severe") || (token == "Moderate") || (token == "Mild")
  return nil
end  # is_symptom

################################################################################
def load_health_checkin( data )
  in_file = InputFile.new( "consolidated_health_checkin.csv" )
  in_file.open_file
  line = in_file.next_line
  while ! in_file.is_end_of_file?
    line = in_file.next_line
    if ! line.nil? && line.length > 0
      tokens = line.split( "," )
      survey_static_id = tokens[0]
      dose = survey_static_id[-1].to_i
      registrant = tokens[1]
      days_since = tokens[5].to_i
      # puts "#{tokens[0]} dose #{dose} registrant #{registrant}"
      # if days_since < 120 && ! data[ registrant ].nil?
      if days_since < 120 && ! data[ registrant ].nil? && ! data[ registrant ][ dose ].nil?
        data[ registrant ][ dose ][ :health ] = {} if data[ registrant ][ dose ][ :health ].nil?       
        # data[ registrant ][ dose ][ :health ][ :started_on ] = tokens[3]
        data[ registrant ][ dose ][ :health ][ :abdominal_pain ] = true if is_symptom( tokens[6] )
        data[ registrant ][ dose ][ :health ][ :chills ] = true if is_symptom( tokens[7] )
        data[ registrant ][ dose ][ :health ][ :diarrhea ] = true if is_symptom( tokens[8] )
        data[ registrant ][ dose ][ :health ][ :fatigue ] = true if is_symptom( tokens[9] )
        data[ registrant ][ dose ][ :health ][ :headache ] = true if is_symptom( tokens[13] )
        data[ registrant ][ dose ][ :health ][ :itching ] = true if is_symptom( tokens[19] )
        data[ registrant ][ dose ][ :health ][ :joint_pain ] = true if is_symptom( tokens[20] )
        data[ registrant ][ dose ][ :health ][ :muscle_or_body_aches ] = true if is_symptom( tokens[21] )
        data[ registrant ][ dose ][ :health ][ :nausea ] = true if is_symptom( tokens[22] )
        data[ registrant ][ dose ][ :health ][ :pain ] = true if is_symptom( tokens[23] )
        data[ registrant ][ dose ][ :health ][ :pregnant ] = true if ! tokens[24].nil? && tokens[24] == "Yes"
        # puts "#{line}" if ! tokens[24].nil? && tokens[24] == "Yes"
        data[ registrant ][ dose ][ :health ][ :rash_outside_injection_site ] = true if is_symptom( tokens[ 26 ] )
        data[ registrant ][ dose ][ :health ][ :redness ] = true if is_symptom( tokens[27] )
        # data[ registrant ][ dose ][ :health ][ :site_reaction ] = tokens[28] if ! tokens[28].nil? && tokens[28].size > 0 && tokens[28] != "None"
        data[ registrant ][ dose ][ :health ][ :swelling ] = true if is_symptom( tokens[29] )
        # data[ registrant ][ dose ][ :health ][ :systemic_reaction ] = tokens[30] if ! tokens[30].nil? && tokens[30].size > 0 && tokens[30] != "None"
        data[ registrant ][ dose ][ :health ][ "vomiting" ] = true if is_symptom( tokens[36] )
      end  # if
    end  # if
  end  # while
  return data
end  # load_health_checkin

################################################################################
def load_registrants( data )
  in_file = InputFile.new( "consolidated_registrants.csv" )
  in_file.open_file
  line = in_file.next_line
  while ! in_file.is_end_of_file?
    line = in_file.next_line
    if ! line.nil? && line.length > 0
      tokens = line.split( "," )
      registrant = tokens[0]
      data[ registrant ] = {} if data[ registrant ].nil?
      data[ registrant ][ :sex ] = tokens[2]
    end  # if
  end  # while
  return data
end  # load_registrants

################################################################################
def summarize_data( data )
  maker_dose_health = {}
  maker_dose_total = {}
  adverse_events = {}
  makers = {}
  doses = {}
  # Tally up the results by vaccine manufacturer, dose, and adverse events.
  data.keys.each do |registrant|
    data[ registrant ].keys.each do |dose|
      manufacturer = data[ registrant ][ dose ][ :manufacturer ]
      makers[ manufacturer ] = true
      doses[ dose ] = true

      # Check if first time seen this manufacturer
      if maker_dose_total[ manufacturer ].nil?
        maker_dose_health[ manufacturer ] = {}
        maker_dose_total[ manufacturer ] = {}
      end  # if

      # Check if first time seen this manufacturer dose
      if maker_dose_total[ manufacturer ][ dose ].nil?
        maker_dose_health[ manufacturer ][ dose ] = {}
        maker_dose_total[ manufacturer ][ dose ] = 0
      end  # if
      maker_dose_total[ manufacturer ][ dose ] += 1

      # Tally the adverse events.
      if ! data[ registrant ][ dose ][ :health ].nil?
        data[ registrant ][ dose ][ :health ].keys.each do |event|
          maker_dose_health[ manufacturer ][ dose ][ event ] = 0 if maker_dose_health[ manufacturer ][ dose ][ event ].nil?
          maker_dose_health[ manufacturer ][ dose ][ event ] += 1 
          adverse_events[ event ] = true
        end  # do
      end  # if
    end  # do
  end  # do

  # Print header line
  print "Manufacturer\tDose"
  adverse_events.keys.each do |event|
    print "\t#{event.to_s}"
  end  # do
  print "\n"

  makers.keys.each do |manufacturer|
    # Tally across all doses
    ae_counts = {}
    ae_total = {}
    adverse_events.keys.each do |event|
      ae_counts[event] = 0
      ae_total[event] = 0
    end  # do

    doses.keys.sort.each do |dose|
      if ! maker_dose_total[ manufacturer ][ dose ].nil?
        print "#{manufacturer}\t#{dose}"

        adverse_events.keys.each do |event|
          total = maker_dose_total[ manufacturer ][ dose ]
          count = 0
          count = maker_dose_health[ manufacturer ][ dose ][ event ] if ! maker_dose_health[ manufacturer ][ dose ][ event ].nil?
          freq = 0
          freq = (count * 100000) / total if total > 0
          print "\t#{count}|#{total}|#{freq}"

          ae_counts[ event ] += count
          ae_total[ event ] += total
        end  # do
  
        print "\n"
      end  # if
    end  # do

    print "#{manufacturer}\tAll"
    adverse_events.keys.each do |event|
      freq = 0
      freq = (ae_counts[ event ] * 100000) / ae_total[ event ] if ae_total[ event ] > 0
      print "\t#{ae_counts[ event ]}|#{ae_total[ event ]}|#{freq}"
    end  # do
    print "\n"
  end  # do
end  # summarize_data

################################################################################
def vsafe_main()
  data = {}
  
  data = load_vaccinations( data )
  # puts "Records loaded: #{data.keys.size}"
#   data = load_registrants( data )
#   puts "Records loaded: #{data.keys.size}"
  data = load_health_checkin( data )
  # puts "Records loaded: #{data.keys.size}"
  summarize_data( data )
end  # vsafe_main

################################################################################

end  # class VsafeSlice

################################################################################
def main()
  app = VsafeSlice.new
  app.vsafe_main()
end  # main

################################################################################

main()

