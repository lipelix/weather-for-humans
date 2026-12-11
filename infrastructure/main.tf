terraform {
  # State in Cloudflare R2 through the S3 API; use_lockfile relies on R2's
  # conditional PutObject. Credentials: AWS_ACCESS_KEY_ID and
  # AWS_SECRET_ACCESS_KEY of an R2 API token scoped to the bucket. Bucket and
  # account come in as variables.
  backend "s3" {
    bucket = var.state_bucket
    key    = "weather-for-humans/terraform.tfstate"
    region = "auto"

    endpoints = {
      s3 = "https://${var.cloudflare_account_id}.r2.cloudflarestorage.com"
    }

    use_lockfile                = true
    use_path_style              = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }

  # State and plans are encrypted before they leave the machine.
  encryption {
    key_provider "pbkdf2" "state" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "state" {
      keys = key_provider.pbkdf2.state
    }

    state {
      method   = method.aes_gcm.state
      enforced = true
    }

    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }

  # OpenTofu: use_lockfile on S3, variables in backend and encryption.
  required_version = ">= 1.10"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.22.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "6.17.0"
    }
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

provider "google" {
  project = var.gcp_project_id
  region  = "us-east1" // Free Tier is only available in us-east1, us-west1, and us-central1 regions
}

output "Cloudflare_account" {
  value = data.cloudflare_account.lipelix_labs
}

data "cloudflare_account" "lipelix_labs" {
  filter = {
    name = "lipelix-labs"
  }
}
