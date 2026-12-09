require 'awestruct/page'

# During `make run`, Awestruct rebuilds a page only when its own source file is
# newer than its output. A Sass entry point like stylesheets/styles.scss never
# changes when one of the partials it imports does, so editing a partial left
# the served CSS stale.
#
# This treats a Sass page as modified whenever any Sass file in its folder (or
# below) is, so editing a partial rebuilds the stylesheet that imports it.
#
# Awestruct's own hook for this (Page#stale_output_callback=) is broken in
# 0.6.7, so this overrides Page#input_mtime instead. Recheck this if Awestruct
# is upgraded.
module JenkinsIo
  module SassPartialStaleness
    SASS_EXTENSIONS = %w[.scss .sass].freeze

    def input_mtime
      mtime = super
      return mtime unless SASS_EXTENSIONS.include?(File.extname(source_path.to_s))

      pattern = File.join(File.dirname(source_path.to_s), '**', '*.{scss,sass}')
      newest = Dir.glob(pattern).map { |file| File.mtime(file) }.max
      return mtime if newest.nil?
      return newest unless mtime.is_a?(Time)

      [mtime, newest].max
    end
  end
end

Awestruct::Page.prepend(JenkinsIo::SassPartialStaleness)
