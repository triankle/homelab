terraform {
  required_providers {
    github = {
      source = "integrations/github"
    }
  }
}

provider "github" {
  owner = "triankle"
}

resource "github_repository" "homelab" {
  name                   = "homelab"
  description            = "homelabb"
  visibility             = "public"
  has_issues             = true
  delete_branch_on_merge = true
}

resource "github_repository_vulnerability_alerts" "homelab" {
  repository = github_repository.homelab.name
  enabled    = true
}
