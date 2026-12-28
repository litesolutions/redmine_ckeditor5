module RedmineCkeditor5
  module PdfPatch
    def formatted_text(text)
      html = super
      html = HTMLEntities.new.decode(html) if RedmineCkeditor5.enabled?
      html
    end

    def RDMwriteHTMLCell(w, h, x, y, txt='', attachments=[], border=0, ln=1, fill=0)
      @tmp_images = []
      super
      @tmp_images.each do |item|
        File.delete(item) if File.file?(item)
      end
    end

    def get_image_filename(attrname, *args)
      img = nil

      if attrname.sub!(/^data:([^\/]+)\/([^;]+);base64,/, '')
        type = $2
        data = attrname.dup

        if @tmp_images.nil?
          @tmp_images = []
        end

        tmp = Tempfile.new([@tmp_images.length.to_s, '.'+type])
        img = tmp.path
        tmp.close

        @tmp_images << img
        File.open(img, 'wb') do |f|
          f.write(Base64.decode64(data))
        end
      else
        img = if attrname.include?("/rich/rich_files/rich_files/")
          Rails.root.join("public#{URI.unescape(attrname)}").to_s
        else
          super(attrname, *args.first(1))
        end
      end
      img
    end
  end
end

Redmine::Export::PDF::ITCPDF.prepend RedmineCkeditor5::PdfPatch
