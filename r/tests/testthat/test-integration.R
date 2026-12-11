# Runs against a service without auth when MICROFVS_TEST_URL is set, e.g. a
# local container: docker run -p 8080:8080 ghcr.io/vibrant-planet-open-science/microfvs
# then MICROFVS_TEST_URL=http://localhost:8080. Its own variable, so tests
# never pick up the MICROFVS_BASE_URL of a real service.
test_that("run simulates a stand on the service", {
  url <- Sys.getenv("MICROFVS_TEST_URL")
  skip_if(url == "", "MICROFVS_TEST_URL is not set")
  stand <- data.frame(
    stand_id = "061608985105", variant = "CA", inv_year = 2016,
    latitude = 41.034483, longitude = -121.65028, location = 514,
    habitat = 46, age = 115, aspect = 158, slope = 10, elevft = 2700,
    basal_area_factor = 0, inv_plot_size = 1, brk_dbh = 999, num_plots = 1,
    site_species = 122, site_index = 32
  )
  trees <- data.frame(
    stand_id = "061608985105", plot_id = 1, tree_id = c(304, 305, 306),
    tree_count = 6.018046, species = c(815, 815, 122),
    diameter = c(10.6, 5.2, 20.1), ht = c(48, NA, 90)
  )

  result <- MicroFvsClient$new(url)$run(stand, trees, template_params = list(num_cycles = 2))

  expect_equal(result$return_code, 0)
  expect_equal(nrow(result$fvs_data$fvs_summary2), 3)
})
