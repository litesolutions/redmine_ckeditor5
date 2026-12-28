module RedmineCkeditor5
  class Hooks < Redmine::Hook::ViewListener
    # Loaded on every page: formatted content is also shown where there is no
    # editor. Literal URL for the same reason as in RedmineCkeditor5::Helper.
    def view_layouts_base_html_head(_context = {})
      return "" unless RedmineCkeditor5.enabled?

      tag(:link, :rel => "stylesheet",
        :href => "#{Redmine::Utils.relative_url_root}/plugin_assets/redmine_ckeditor5/stylesheets/redmine_ckeditor5/content.css")
    end
  end
end
