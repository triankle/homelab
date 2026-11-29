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
  description            = "Mon homelab DevSecOps"
  visibility             = "public"
  has_issues             = true
  delete_branch_on_merge = true

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }
}

resource "github_repository_vulnerability_alerts" "homelab" {
  repository = github_repository.homelab.name
  enabled    = true
}

resource "github_branch_protection" "main" {
  repository_id           = github_repository.homelab.node_id
  pattern                 = "main"
  allows_deletions        = false
  allows_force_pushes     = false
  required_linear_history = true
  enforce_admins          = false
}
