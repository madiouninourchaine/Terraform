region            = "us-east-1"

vpc_cidr          = "10.1.0.0/16"   # différent de dev
allowed_ssh_cidr  = "0.0.0.0/0"

env               = "staging"
project_name      = "MyProject"

instance_count    = 2
ami               = "ami-0dda28e5df2d25176"
instance_type     = "t4g.micro"

bucket_name       = "myproject-staging-bucket"
dynamodb_table    = "myproject-staging-locks"

db_username       = "admin"
db_password       = "Admin123"
db_name           = "stagingdb"
db_instance_class = "db.t3.micro"

efs_enabled       = true
