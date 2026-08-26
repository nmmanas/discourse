import { find, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import AdminReportStackedChart from "discourse/admin/components/admin-report-stacked-chart";
import loadChartJS from "discourse/lib/load-chart-js";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import I18n from "discourse-i18n";

module("Integration | Component | AdminReportStackedChart", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.originalDateMonthFormat =
      I18n.translations[I18n.locale].js.dates.tiny.date_month;
    this.originalDateYearFormat =
      I18n.translations[I18n.locale].js.dates.tiny.date_year;
  });

  hooks.afterEach(function () {
    I18n.translations[I18n.locale].js.dates.tiny.date_month =
      this.originalDateMonthFormat;
    I18n.translations[I18n.locale].js.dates.tiny.date_year =
      this.originalDateYearFormat;
  });

  test("formats daily date-only ticks with the localized date format", async function (assert) {
    I18n.translations[I18n.locale].js.dates.tiny.date_month =
      "[day] D [month] MM";
    this.model = {
      start_date: "2026-01-01",
      end_date: "2026-01-02",
      data: [
        {
          label: "Pageviews",
          data: [
            { x: "2026-01-01", y: 1 },
            { x: "2026-01-02", y: 2 },
          ],
        },
      ],
    };

    await render(
      <template><AdminReportStackedChart @model={{this.model}} /></template>
    );

    const Chart = await loadChartJS();
    const chart = Chart.getChart(find("canvas"));

    assert.deepEqual(
      chart.scales.x.ticks.map((tick) => tick.label),
      ["day 1 month 01", "day 2 month 01"],
      "date-only buckets keep their UTC calendar dates and use the localized format"
    );
  });

  test("formats monthly ticks with the localized month and year format", async function (assert) {
    I18n.translations[I18n.locale].js.dates.tiny.date_year =
      "YYYY [year] MM [month]";
    this.model = {
      start_date: "2025-01-01",
      end_date: "2025-02-28",
      data: [
        {
          label: "Pageviews",
          data: [
            { x: "2025-01-01", y: 1 },
            { x: "2025-02-01", y: 2 },
          ],
        },
      ],
    };
    this.options = { chartGrouping: "monthly" };

    await render(
      <template>
        <AdminReportStackedChart
          @model={{this.model}}
          @options={{this.options}}
        />
      </template>
    );

    const Chart = await loadChartJS();
    const chart = Chart.getChart(find("canvas"));

    assert.deepEqual(
      chart.scales.x.ticks.map((tick) => tick.label),
      ["2025 year 01 month", "2025 year 02 month"],
      "monthly buckets use the localized month and year format"
    );
  });
});
