class GamesController < ApplicationController
  VOWELS = %w[A E I O U Y].freeze

  def new
    consonants = ('A'..'Z').to_a - VOWELS
    @letters = Array.new(5) { VOWELS.sample } + Array.new(5) { consonants.sample }
    @letters.shuffle!
  end

  def score
    @letters = params[:letters].split
    @word = params[:word].upcase.strip

    if valid_from_grid?
      if valid_english_word?(@word.downcase)
        @result = :valid
        @message = "\"#{@word}\" is a valid word! Well done!"
        session[:score] = (session[:score] || 0) + @word.length
      else
        @result = :invalid_word
        @message = "\"#{@word}\" is not a valid English word."
      end
    else
      @result = :invalid_grid
      @message = "\"#{@word}\" cannot be built from the given letters."
    end

    @total_score = session[:score] || 0
  end

  private

  def valid_from_grid?
    remaining = @letters.dup
    @word.chars.all? do |char|
      idx = remaining.index(char)
      return false unless idx
      remaining.delete_at(idx)
      true
    end
  end

  def valid_english_word?(word)
    require "net/http"
    uri = URI("https://api.dictionaryapi.dev/api/v2/entries/en/#{word}")
    response = Net::HTTP.get_response(uri)
    response.code == "200"
  rescue StandardError
    false
  end
end
