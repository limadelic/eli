RSpec.describe Eli::Rules do
  %w[core fork local].each do |kind|
    it "gives the #{kind} lines with the limits" do
      expect(described_class.lines(kind)).to include(
        "- A row in Todo or Rules has #{Eli::Limits::ROW} characters or fewer.",
        "- A key is 1 to #{Eli::Limits::KEY} words.",
        "- Todo has #{Eli::Limits::TODO} rows or fewer. Rules has #{Eli::Limits::RULES} rows or fewer."
      )
    end
  end
end
