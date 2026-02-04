module "keypair" {
  source = "./modules/keypair"
}

module "ec2" {
  source   = "./modules/ec2"
  key_name = module.keypair.key_name
}
