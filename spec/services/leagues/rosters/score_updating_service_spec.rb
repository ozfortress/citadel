require 'rails_helper'

describe Leagues::Rosters::ScoreUpdatingService do
  context 'when a match allows a draw and only match points count' do
    let(:league) do
      create(:league, points_per_round_win: 0, points_per_round_draw: 0, points_per_round_loss: 0,
                      points_per_match_win: 3, points_per_match_draw: 1, points_per_match_loss: 0)
    end
    let(:division) { create(:league_division, league:) }

    def match_points(scores)
      match = build(:league_match, division:, has_winner: false, status: :confirmed)
      scores.each do |home, away|
        match.rounds.build(map: create(:map), home_team_score: home, away_team_score: away)
      end
      match.save!

      [match.home_team.reload.points, match.away_team.reload.points]
    end

    it 'awards a home win when the home team wins both sets' do
      expect(match_points([[2, 1], [3, 0]])).to eq([3, 0])
    end

    it 'awards an away win when the away team wins both sets' do
      expect(match_points([[1, 2], [0, 3]])).to eq([0, 3])
    end

    it 'awards a draw for split sets even when the aggregate scores differ' do
      expect(match_points([[3, 0], [1, 2]])).to eq([1, 1])
    end
  end
end
