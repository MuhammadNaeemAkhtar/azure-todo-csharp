variable "prefix" { 
    type = string 
    default = "bdo-devops" 
}
variable "location" { 
    type = string 
    default = "westeurope" 
}
variable "aks_node_count" { 
    type = number 
    default = 1
}
variable "aks_node_vm_size" { 
    type = string 
    default = "Standard_D2_v3" 
}
variable "acr_sku" { 
    type = string 
    default = "Standard" 
}
