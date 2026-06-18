variable "tailscale_tailnet" {
  type        = string
  description = "Name of the Tailscale Network"
}

variable "tailscale_api_key" {
  type        = string
  description = "Api Key in Target Tailscale account"
  sensitive = true
}
