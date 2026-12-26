require_relative '../../spec_helper'

RSpec.describe Eli::Agent::Front do
  def faults(text, kind = 'agent', file = 'mars/SKILL.md')
    described_class.new(text, kind, file).faults
      .map { |fault| "#{fault.line} #{fault.text}" }
  end

  def skill(name, file)
    faults(front("name: #{name}", 'description: Fixture.'), 'skill', file)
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

  it 'reports a frontmatter that is not closed' do
    expect(faults("---\nname: mars\ndescription: Fixture.\n"))
      .to eq(['1 frontmatter has no closing "---"'])
  end

  it 'reports a frontmatter that is not closed after blank lines' do
    expect(faults("---\n\nname: mars\n"))
      .to eq(['1 frontmatter has no closing "---"'])
  end

  it 'reports a frontmatter that is not closed with windows line ends' do
    expect(faults("---\r\nname: mars\r\n"))
      .to eq(['1 frontmatter has no closing "---"'])
  end

  it 'reports a frontmatter that is not closed after a byte order mark' do
    expect(faults("\uFEFF---\nname: mars\n"))
      .to eq(['1 frontmatter has no closing "---"'])
  end

  it 'keeps the missing fields when no key is below the dashes' do
    expect(faults("---\nMars text\n")).to eq(missing)
  end

  it 'keeps the missing fields when text is below the dashes after a blank' do
    expect(faults("---\n\n# Mars\n")).to eq(missing)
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

  it 'reports a key written two times as a frontmatter that does not parse' do
    lines = ['name: mars', 'name: mars', 'description: Fixture.']
    expect(faults(front(*lines))).to eq(['1 frontmatter does not parse'])
  end

  it 'reports a key written two times in a nested map' do
    lines = ['name: mars', 'description: Fixture.', 'x:', '  a: 1', '  a: 2']
    expect(faults(front(*lines))).to eq(['1 frontmatter does not parse'])
  end

  it 'reports a tag in a frontmatter with a float' do
    expect(faults(front('name: mars', 'description: !!float abc')))
      .to eq(['3 frontmatter has a tag !!float, eli takes no tags'])
  end

  it 'reports a tag that harms nothing' do
    expect(faults(front('name: mars', 'description: !!str x')))
      .to eq(['3 frontmatter has a tag !!str, eli takes no tags'])
  end

  it 'reports each tag in the order of the file' do
    expect(faults(front('name: !!str mars', 'description: !!float abc')))
      .to eq(
        [
          '2 frontmatter has a tag !!str, eli takes no tags',
          '3 frontmatter has a tag !!float, eli takes no tags'
        ]
      )
  end

  it 'reports a tag on a list at the line where it stands' do
    text = front(
      'name: mars', 'description: Fixture.', 'skills: !!seq', '  - pluto'
    )
    expect(faults(text))
      .to eq(['4 frontmatter has a tag !!seq, eli takes no tags'])
  end

  it 'reports only the tag when a tag comes with a missing name' do
    expect(faults(front('description: !!float abc')))
      .to eq(['2 frontmatter has a tag !!float, eli takes no tags'])
  end

  it 'reports a tag in a skill' do
    text = front('name: wide', 'description: !!float abc')
    expect(faults(text, 'skill', 'wide/SKILL.md'))
      .to eq(['3 frontmatter has a tag !!float, eli takes no tags'])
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

  it 'accepts an agent name with a dot' do
    expect(faults(front('name: mars.sol', 'description: Fixture.'))).to eq([])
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

  it 'keeps the line of a name after a key that is an alias' do
    text = front(
      'base: &mars moon', '*mars: 1',
      "name: #{'a' * 257}", 'description: Fixture.'
    )
    expect(faults(text)).to eq(['4 name 257 > 256'])
  end

  it 'checks an alias name as its anchor value on the alias line' do
    text = front(
      "base: &long #{'a' * 257}", 'name: *long', 'description: Fixture.'
    )
    expect(faults(text)).to eq(['3 name 257 > 256'])
  end

  it 'checks an alias description that is a map as not a string' do
    text = front('base: &b', '  a: 1', 'name: mars', 'description: *b')
    expect(faults(text)).to eq(['5 description is not a string'])
  end

  it 'takes the fields of a merge key' do
    text = front(
      'base: &b', '  name: mars', '  description: Fixture.', '<<: *b'
    )
    expect(faults(text)).to eq([])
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
    text = front('name: wide', "description: #{'d' * 1100}")
    expect(faults(text, 'skill', 'wide/SKILL.md'))
      .to eq(['3 description 1100 > 1024'])
  end

  it 'reports a skill name of 65 characters' do
    name = "#{'mars' * 16}s"
    text = front("name: #{name}", 'description: Fixture.')
    expect(faults(text, 'skill', "#{name}/SKILL.md"))
      .to eq(['2 name 65 > 64'])
  end

  it 'reports a skill name that is not its folder name' do
    expect(skill('pluto', 'mars/SKILL.md'))
      .to eq(['2 name pluto is not its folder mars'])
  end

  it 'reports a skill name with a capital' do
    expect(skill('Mars', 'Mars/SKILL.md'))
      .to eq(['2 name Mars has a character other than a-z, 0-9 and dash'])
  end

  it 'reports a skill name with a space' do
    expect(skill('mars sun', 'mars sun/SKILL.md'))
      .to eq(['2 name mars sun has a character other than a-z, 0-9 and dash'])
  end

  it 'reports a skill name with a dot' do
    expect(skill('mars.sun', 'mars.sun/SKILL.md'))
      .to eq(['2 name mars.sun has a character other than a-z, 0-9 and dash'])
  end

  it 'reports a skill name with an underscore' do
    expect(skill('mars_sun', 'mars_sun/SKILL.md'))
      .to eq(['2 name mars_sun has a character other than a-z, 0-9 and dash'])
  end

  it 'reads the folder of a path with a dot segment' do
    expect(skill('mars', './mars/SKILL.md')).to eq([])
  end

  it 'reads the folder of an absolute path' do
    expect(skill('mars', '/home/moon/mars/SKILL.md')).to eq([])
  end
end
