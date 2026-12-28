resource "aws_s3_bucket" "db_migrations" {
  bucket = "omnifit-db-migrations"

  tags = {
    Name = "omnifit-db-migrations"
  }
}