# Run using bin/ci

CI.run do
  step "Setup", "ruby bin/setup --skip-server"

  step "Style: Ruby", "ruby bin/rubocop"

  step "Security: Gem audit", "ruby bin/bundler-audit"
  step "Security: NPM vulnerability audit", "npm audit --audit-level=high"
  step "Security: Brakeman code analysis", "ruby bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
  step "Tests: Rails", "ruby bin/rails test"
  step "Tests: Seeds", "ruby -e \"ENV['RAILS_ENV'] = 'test'; exec Gem.ruby, 'bin/rails', 'db:seed:replant'\""

  # Optional: Run system tests
  # step "Tests: System", "bin/rails test:system"

  # Optional: set a green GitHub commit status to unblock PR merge.
  # Requires the `gh` CLI and `gh extension install basecamp/gh-signoff`.
  # if success?
  #   step "Signoff: All systems go. Ready for merge and deploy.", "gh signoff"
  # else
  #   failure "Signoff: CI failed. Do not merge or deploy.", "Fix the issues and try again."
  # end
end
