require_relative '../spec_helper'

RSpec.describe Eli::Agent::Front do
  def faults(text, kind = 'agent')
    described_class.new(text, kind).faults
      .map { |fault| "#{fault.line} #{fault.text}" }
  end

  let(:bomb) do
    [
      'a: &a [x, x, x, x, x, x, x, x, x, x]',
      'b: &b [*a, *a, *a, *a, *a, *a, *a, *a, *a, *a]',
      'c: &c [*b, *b, *b, *b, *b, *b, *b, *b, *b, *b]'
    ]
  end

  def front(*lines)
    "---\n#{lines.join("\n")}\n---\n"
  end

  let(:missing) { ['1 description missing', '1 name missing'] }

  it 'reports name and description missing with no front matter' do
    expect(faults("# Mars\n")).to eq(missing)
  end

  it 'reports name and description missing when unclosed' do
    expect(faults("---\nname: mars\ndescription: Fixture.\n")).to eq(missing)
  end

  it 'reports name and description missing when empty' do
    expect(faults('')).to eq(missing)
  end

  it 'reports name and description missing when not a map' do
    expect(faults("---\n- mars\n- moon\n---\n")).to eq(missing)
  end

  it 'reports broken yaml as a frontmatter that does not parse' do
    expect(faults("---\nname: [mars\ndescription: Fixture.\n---\n"))
      .to eq(['1 frontmatter does not parse'])
  end

  it 'reports an undefined alias as a frontmatter that does not parse' do
    expect(faults(front('name: *sol', 'description: Fixture.')))
      .to eq(['1 frontmatter does not parse'])
  end

  it 'reports a name that is missing' do
    expect(faults(front('description: Fixture.'))).to eq(['1 name missing'])
  end

  it 'reports an empty name as missing' do
    expect(faults(front('name: ""', 'description: Fixture.')))
      .to eq(['1 name missing'])
  end

  it 'reports a null name as missing' do
    expect(faults(front('name:', 'description: Fixture.')))
      .to eq(['1 name missing'])
  end

  it 'accepts a number name' do
    expect(faults(front('name: 42', 'description: Fixture.'))).to eq([])
  end

  it 'reports a name with a colon' do
    expect(faults(front('name: mars:sol', 'description: Fixture.')))
      .to eq(['2 name mars:sol has a colon'])
  end

  it 'reports a name with a colon after a dash' do
    expect(faults(front('name: mars:-sol', 'description: Fixture.')))
      .to eq(['2 name mars:-sol has a colon'])
  end

  it 'reports a name with a dash at the start' do
    expect(faults(front('name: -mars', 'description: Fixture.')))
      .to eq(['2 name -mars starts with a dash'])
  end

  it 'accepts a name of 256 characters' do
    expect(faults(front("name: #{'mars' * 64}", 'description: Fixture.')))
      .to eq([])
  end

  it 'reports a name of 257 characters' do
    expect(faults(front("name: #{'mars' * 64}s", 'description: Fixture.')))
      .to eq(['2 name 257 > 256'])
  end

  it 'reports a description that is missing' do
    expect(faults(front('name: mars'))).to eq(['1 description missing'])
  end

  it 'reports an empty description as missing' do
    expect(faults(front('name: mars', 'description: ""')))
      .to eq(['1 description missing'])
  end

  it 'accepts a description of 1024 characters' do
    expect(faults(front('name: mars', "description: #{'moon' * 256}")))
      .to eq([])
  end

  it 'reports a description of 1025 characters' do
    expect(faults(front('name: mars', "description: #{'moon' * 256}s")))
      .to eq(['3 description 1025 > 1024'])
  end

  it 'accepts a block description with a pipe' do
    expect(faults(front('name: mars', 'description: |', '  mars', '  moon')))
      .to eq([])
  end

  it 'counts a folded description after its folding' do
    expect(
      faults(
        front(
          'name: mars', 'description: >',
          "  #{'moon' * 128}", "  #{'moon' * 128}"
        )
      )
    )
      .to eq(['3 description 1025 > 1024'])
  end

  it 'accepts a quoted description with a colon' do
    expect(faults(front('name: mars', 'description: "mars: moon"'))).to eq([])
  end

  it 'reports a name that is a list' do
    expect(faults(front('name: [mars]', 'description: Fixture.')))
      .to eq(['2 name is not a string'])
  end

  it 'reports a description that is a map' do
    expect(faults(front('name: mars', 'description:', '  sol: moon')))
      .to eq(['3 description is not a string'])
  end

  it 'reads windows line ends and keeps the line' do
    expect(faults("---\r\nname: mars:sol\r\ndescription: Fixture.\r\n---\r\n"))
      .to eq(['2 name mars:sol has a colon'])
  end

  it 'reads a byte order mark and keeps the line' do
    expect(faults("\uFEFF#{front('name: -mars', 'description: Fixture.')}"))
      .to eq(['2 name -mars starts with a dash'])
  end

  it 'accepts an accented name and description' do
    expect(faults(front('name: mars', 'description: sól'))).to eq([])
  end

  it 'counts accented characters one each' do
    expect(faults(front('name: mars', "description: #{'é' * 1025}")))
      .to eq(['3 description 1025 > 1024'])
  end

  it 'counts an emoji as one character' do
    expect(faults(front('name: mars', "description: #{'😀' * 1024}"))).to eq([])
    expect(faults(front('name: mars', "description: #{'😀' * 1025}")))
      .to eq(['3 description 1025 > 1024'])
  end

  it 'ignores the body after the front matter' do
    expect(faults(front('name: mars', 'description: Fixture.') + "# Mars\n"))
      .to eq([])
  end

  it 'reports a map name as not a string' do
    expect(faults(front('name:', '  first: moon', 'description: Fixture.')))
      .to eq(['2 name is not a string'])
  end

  it 'reports a list description as not a string' do
    expect(faults(front('name: moon', 'description: [mars, pluto]')))
      .to eq(['3 description is not a string'])
  end

  it 'reports an alias bomb name as not a string' do
    expect(faults(front(*bomb, 'name: *c', 'description: Fixture.')))
      .to eq(['5 name is not a string'])
  end

  it 'reports an alias bomb description as not a string' do
    expect(faults(front(*bomb, 'name: moon', 'description: *c')))
      .to eq(['6 description is not a string'])
  end

  it 'keeps the line of a quoted name key' do
    expect(faults("---\ndescription: Fixture.\n\"name\": {}\n---\n"))
      .to eq(['3 name is not a string'])
  end

  it 'keeps the line of a spaced description key' do
    expect(faults(front('name: moon', 'description : [mars]')))
      .to eq(['3 description is not a string'])
  end

  it 'counts a long description with a quoted key' do
    expect(faults(front('name: moon', "\"description\": #{'d' * 1100}")))
      .to eq(['3 description 1100 > 1024'])
  end

  it 'accepts windows line ends' do
    expect(faults("---\r\nname: moon\r\ndescription: Fixture.\r\n---\r\n"))
      .to eq([])
  end

  it 'reads a byte order mark and reports the missing description' do
    expect(faults("\uFEFF#{front('name: sun')}"))
      .to eq(['1 description missing'])
  end

  it 'reports a skill description of 1100 characters' do
    expect(
      faults(front('name: wide', "description: #{'d' * 1100}"), 'skill')
    )
      .to eq(['3 description 1100 > 1024'])
  end

  it 'reports a skill name of 65 characters' do
    name = "name: #{'mars' * 16}s"
    expect(faults(front(name, 'description: Fixture.'), 'skill'))
      .to eq(['2 name 65 > 64'])
  end
end
