# What the cells took over (ADR-0023): the catch-all of each zone, the domains
# of the sending service and the identity of the company's domain. Each block
# makes this state forget an object without removing it.

removed {
  from = cloudflare_email_routing_catch_all.this
  lifecycle {
    destroy = false
  }
}

removed {
  from = mailtrap_domain.sending
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_sesv2_email_identity.company
  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_sesv2_email_identity_mail_from_attributes.company
  lifecycle {
    destroy = false
  }
}
