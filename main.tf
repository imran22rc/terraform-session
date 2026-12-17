# RSA key of size 4096 bits
resource "tls_private_key" "rsa-4096-example" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# create aws key pair and register public key to aws portal
resource "aws_key_pair" "deployer" {
  key_name   = var.aws_key_name
  public_key = tls_private_key.rsa-4096-example.public_key_openssh
  depends_on = [tls_private_key.rsa-4096-example]
}

# store private key in current machine
resource "local_file" "imran-keyname-file" {
  content    = tls_private_key.rsa-4096-example.private_key_pem
  filename   = "${path.module}/${var.aws_key_name}.pem"
  depends_on = [aws_key_pair.deployer]
}


# Creating ec3 vm

resource "aws_instance" "vm1" {
  ami           = var.aws_ami_id
  instance_type = var.vm_size
  key_name      = var.aws_key_name
  # security group
  vpc_security_group_ids = [aws_security_group.allow_tls.id]
  depends_on             = [aws_key_pair.deployer]

  # VM Name
  tags = {
    Name = var.vm_name
  }

  provisioner "file" {
    source      = "hck.sh"      # local file in your code-server workspace
    destination = "/tmp/hck.sh" # remote VM path
  }

  # provision to install httpd
  provisioner "remote-exec" {
    inline = [
      "sudo dnf install httpd -y",
      #"echo Server Up | sudo tee /var/www/html/health",
      "sudo systemctl enable --now httpd",
      "sudo chmod +x /tmp/hck.sh",
      "sudo /tmp/hck.sh"
    ]
  }

  # define connection to login into vm using ssh
  connection {
    type        = "ssh"
    user        = "ec2-user"
    host        = self.public_ip
    timeout     = "3m"
    private_key = file("${path.module}/${var.aws_key_name}.pem")
  }


}

# call exisitng VPC - virtual private cloud
data "aws_vpc" "selected" {
  id = var.vpc_existing_id
}

# create security group
resource "aws_security_group" "allow_tls" {
  name        = "allow_tls-${var.vm_name}"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = data.aws_vpc.selected.id

  tags = {
    Name = "security-${var.vm_name}"
  }
}

# add ingress rule to security group we created
resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80

  tags = {
    Name = "HTTP-INGRESS-RULE-IPV4"
  }
}

# Allow 22 port for ssh 
resource "aws_vpc_security_group_ingress_rule" "allow_22_port_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22

  tags = {
    Name = "HTTP-INGRESS-RULE-SSH"
  }
}

# allow all outgoing connection for ipv4
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports

  tags = {
    Name = "HTTP-ENGRESS-RULE-IPV4"
  }
}

# allow all outgoing ipv6 destination
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv6" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1" # semantically equivalent to all ports

  tags = {
    Name = "HTTP-ENGRESS-RULE-IPV6"
  }
}