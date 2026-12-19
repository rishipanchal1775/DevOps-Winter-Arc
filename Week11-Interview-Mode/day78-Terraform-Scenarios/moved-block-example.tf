moved {
  from = aws_subnet.private
  to   = module.network.aws_subnet.private
}
