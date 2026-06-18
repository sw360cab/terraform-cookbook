variable "tailscale_tailnet" {
  description = "Name of target Tailnet"
}

variable "tailscale_api_key" {
  type        = string
  description = "Api Key in Target Tailscale account"
  sensitive = true
}

variable "tailscale_tags" {
  type        = list(string)
  description = "tags to apply to the given instance"
  default     = ["tag:machine"]
}
