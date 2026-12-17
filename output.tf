output "imran_ec2_instance_vm1_id" {
  value = aws_instance.vm1.id
}

output "imran_ec2_instance_vm1_name" {
  value = aws_instance.vm1.tags["Name"]
}

output "imran_ec2_instance_pub_ip" {
  value = aws_instance.vm1.public_ip
}

output "imran_ec2_instance_state" {
  value = aws_instance.vm1.instance_state
}

resource "local_file" "public_ipstore" {
  content  = "IP:${aws_instance.vm1.public_ip}"
  filename = "${path.module}/test.txt"
}