RSpec.shared_context 'with headings' do
  def sections
    ['## Locals', '## Riley', '## Todo', '## Plans', '## Cards', '## Rules']
  end

  def rows(*texts)
    first = texts.index { |text| !text.strip.empty? }.to_i + 1
    texts.each_with_index.filter_map do |text, place|
      row(text, place + 1, top: place + 1 == first) if mark?(text)
    end
  end

  def mark?(text)
    text.start_with?('#', '-', '*')
  end

  def row(text, line, shown: text, top: line == 1)
    found = Object.new
    fields(text, line, top).merge(shown:).each do |name, value|
      stub(found, name).returns(value)
    end
    found
  end

  def fields(text, line, top)
    {
      line:, text:, top:, mark: mark(text),
      heading?: text.start_with?('#'), ruled?: text.start_with?('-'),
      owner: nil
    }
  end

  def mark(text)
    text.start_with?('#') ? nil : text[/\A\S+/]
  end
end
