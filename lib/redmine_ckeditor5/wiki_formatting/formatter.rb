module RedmineCkeditor5::WikiFormatting
  class Formatter
    include Redmine::WikiFormatting::LinksHelper
    include ActionView::Helpers::SanitizeHelper

    def initialize(text, options = {})
      @text = text
      @options = options
    end

    def to_html(&block)
      preserved = []
      text = @text.gsub(/<pre>\s*(.*?)\s*<\/pre>/m) {|m|
        content = if matched = $1.match(/<code\s+class="(\w+)">[\r\n]*(.*?)[\r\n]*<\/code>/m)
          lang, code = matched.captures
          # `code` is the stored HTML, already entity-escaped (e.g. "&lt;div&gt;").
          # Redmine::SyntaxHighlighting expects raw source text and escapes it
          # itself, so without decoding first, "&lt;" would be escaped a
          # second time into "&amp;lt;" and show up literally on the page.
          code = Redmine::SyntaxHighlighting.highlight_by_language(CGI.unescapeHTML(code), lang)
          %Q[<pre>\n<code class="#{lang} syntaxhl">#{code}</code>\n</pre>]
        else
          m
        end
        preserved.push(content)
        "____preserved_#{preserved.size}____"
      }.gsub(/{{.*?}}/m) {|m|
        preserved.push(m)
        "____preserved_#{preserved.size}____"
      }

      auto_link!(text)
      preserved.each.with_index(1) {|content, i|
        text.gsub!("____preserved_#{i}____", content)
      }

      # Must run after the preserved blocks are back: they hold user HTML too.
      text = ActionController::Base.helpers.sanitize(text,
        :tags => RedmineCkeditor5.allowed_tags,
        :attributes => RedmineCkeditor5.allowed_attributes
      )
      resolve_images(text)
    end

    private

    # Redmine 7 resolves inline attachments (<img src="photo.png">) and @2x
    # images in each formatter, through these scrubbers. Redmine 6 does not
    # have them: ApplicationHelper#textilizable does it after the formatter.
    def resolve_images(text)
      return text unless Redmine::WikiFormatting.const_defined?(:InlineAttachmentsScrubber)
      return text unless text.include?("<img")

      scrubbers = [Redmine::WikiFormatting::HiresImagesScrubber.new]
      unless @options[:inline_attachments] == false
        scrubbers.unshift(Redmine::WikiFormatting::InlineAttachmentsScrubber.new(@options))
      end

      fragment = Loofah.html5_fragment(text)
      scrubbers.each {|scrubber| fragment.scrub!(scrubber)}
      fragment.to_s
    end
  end
end
