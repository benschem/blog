# frozen_string_literal: true

# rubocop:disable Layout/LineLength
module MarkdownHelper
  OPTIONS = {
    no_intra_emphasis: true, # do not parse emphasis inside of words. Strings such as foo_bar_baz will not generate <em> tags
    tables: true, # parse tables, PHP-Markdown style
    fenced_code_blocks: true, # parse fenced code blocks, PHP-Markdown style. Blocks delimited with 3 or more ~ or backticks will be considered as code, without the need to be indented. An optional language name may be added at the end of the opening fence for the code block
    autolink: true, # parse links even when they are not enclosed in <> characters. Autolinks for the http, https and ftp protocols will be automatically detected. Email addresses and http links without protocol, but starting with www are also handled
    disable_indented_code_blocks: true, # do not parse usual markdown code blocks. Markdown converts text with four spaces at the front of each line to code blocks. This option prevents it from doing so. Recommended to use with fenced_code_blocks: true.
    strikethrough: true, # parse strikethrough, PHP-Markdown style. Two ~ characters mark the start of a strikethrough, e.g. this is ~~good~~ bad
    lax_spacing: true, # HTML blocks do not require to be surrounded by an empty line as in the Markdown standard
    space_after_headers: true, # A space is always required between the hash at the beginning of a header and its name, e.g. #this is my header would not be a valid header
    superscript: true, # parse superscripts after the ^ character; contiguous superscripts are nested together, and complex values can be enclosed in parenthesis, e.g. this is the 2^(nd) time
    underline: true, # parse underscored emphasis as underlines. This is _underlined_ but this is still *italic*
    highlight: true, # parse highlights. This is ==highlighted==. It looks like this: <mark>highlighted</mark>
    quote: true, # parse quotes. This is a "quote". It looks like this: <q>quote</q>
    footnotes: true, # parse footnotes, PHP-Markdown style. A footnote works very much like a reference-style link: it consists of a marker next to the text (e.g. This is a sentence.[^1]) and a footnote definition on its own line anywhere within the document (e.g. [^1]: This is a footnote.)
    hard_wrap: true # insert HTML <br> tags inside paragraphs where the original Markdown document had newlines (by default, Markdown ignores these newlines)
  }.freeze

  def markdown_to_html(markdown_text)
    html_renderer = ::Redcarpet::Render::HTML.new(hard_wrap: true) # :hard_wrap: insert HTML <br> tags inside paragraphs where the original Markdown document had newlines (by default, Markdown ignores these newlines)
    markdown = ::Redcarpet::Markdown.new(html_renderer, OPTIONS)
    markdown.render(markdown_text).html_safe # rubocop:disable Rails/OutputSafety
  end

  def headings_from(text)
    toc_renderer = Redcarpet::Render::HTML_TOC.new(nesting_level: 1..3) # Render H1 to H3 headers
    markdown = Redcarpet::Markdown.new(toc_renderer)
    markdown.render(text).html_safe # rubocop:disable Rails/OutputSafety
  end
end
# rubocop:enable Layout/LineLength
