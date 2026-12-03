terraform {
  backend "s3" {
    bucket       = "platformops-tfstate-962465354377-ap-southeast-2"
    key          = "development/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
