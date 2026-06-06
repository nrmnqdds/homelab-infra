variable "proxmox_password" {
  type = string
  description = "Login password"
  default = ""
  sensitive = true
}

variable "api_token" {
  type = string
  description = "PVE API token in the format of 'user@realm!tokenid=tokenvalue'"
  default = ""
  sensitive = true
}
