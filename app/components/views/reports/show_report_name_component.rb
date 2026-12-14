# frozen_string_literal: true

module Views
  module Reports
    class ShowReportNameComponent < ApplicationViewComponent
      def initialize(report)
        @report = report
        super()
      end

      def call
        # Keys ending in `_html` escape the interpolated address and invariant,
        # which may contain markup submitted by collectivities or the API.
        key = ".#{i18n_prefix}.#{@report.form_type}_html"

        t(key, address:, invariant:)
      end

      def i18n_prefix
        if @report.situation_invariant? && !@report.form_type.start_with?("creation_local_")
          "with_invariant"
        elsif address.present?
          "with_address"
        else
          "blank"
        end
      end

      def invariant
        @report.situation_invariant
      end

      def address
        @report.computed_address
      end
    end
  end
end
