resource "hcloud_zone" "wiro_world" {
  name = "wiro.world"
  mode = "primary"

  delete_protection = true
}

## Portals

resource "hcloud_zone_rrset" "wiro_world-weirdrow_portal-a" {
  zone = hcloud_zone.wiro_world.name
  name = "weird-row.portal"
  type = "A"
  records = [
    { value = local.network.weird-row-v4-server },
  ]
  labels = {
    portal = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-weirdrow_portal-aaaa" {
  zone = hcloud_zone.wiro_world.name
  name = "weird-row.portal"
  type = "AAAA"
  records = [
    { value = local.network.weird-row-v6-server },
  ]
  labels = {
    portal = "",
  }
}

## Hosted services

resource "hcloud_zone_rrset" "wiro_world-knot-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "knot"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-headscale-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "headscale"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-auth-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "auth"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-news-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "news"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-stats-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "stats"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-status-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "status"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-vault-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "vault"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-pds-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "pds"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
  labels = {
    atproto = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-wildcard_pds-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "*.pds"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
  labels = {
    atproto = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-cdav-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "cdav"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-hedgedoc-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "hedgedoc"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-static-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "static"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-jellyfin-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "jellyfin"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-transfer-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "transfer"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-git-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "git"
  type = "CNAME"
  records = [
    { value = "weird-row.portal" },
  ]
}

## External services

resource "hcloud_zone_rrset" "wiro_world-tl-a" {
  zone = hcloud_zone.wiro_world.name
  name = "@"
  type = "A"
  records = [
    { value = local.network.grebedoc-v4 },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-tl-aaaa" {
  zone = hcloud_zone.wiro_world.name
  name = "@"
  type = "AAAA"
  records = [
    { value = local.network.grebedoc-v6 },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-gitpageschallenge-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_git-pages-challenge"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("1503c07e1e0a39400d42221fb9df3dcf2fc83b1b71f27bd92ca6819e6296a558") },
  ]
}

resource "hcloud_zone_rrset" "wiro_world-kalei-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "kalei"
  type = "CNAME"
  records = [
    { value = "grebedoc.dev." },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-gitpageschallenge_kalei-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_git-pages-challenge.kalei"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("6c44222e68c0ee7c495958d06cfeb73a21158a4a55c3fbef6ff50280c6e5d5d8") },
  ]
}

resource "hcloud_zone_rrset" "wiro_world-rustdocs_kalei-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "rust-docs.kalei"
  type = "CNAME"
  records = [
    { value = "grebedoc.dev." },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-gitpageschallenge_rustdocs_kalei-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_git-pages-challenge.rust-docs.kalei"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("5a999a1272083d86a2826fb08809df85409705087ec2b8a6c74ac3fca313696c") },
  ]
}

resource "hcloud_zone_rrset" "wiro_world-usp-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "usp"
  type = "CNAME"
  records = [
    { value = "grebedoc.dev." },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-gitpageschallenge_usp-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_git-pages-challenge.usp"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("6bfe7a2c03ec020f6653d86b408d48455537840c36f2885393bf5aca53a32fdc") },
  ]
}

resource "hcloud_zone_rrset" "wiro_world-cypdf-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "cypdf"
  type = "CNAME"
  records = [
    { value = "grebedoc.dev." },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-gitpageschallenge_cypdf-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_git-pages-challenge.cypdf"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("2623f9c09a5dafae04f5610fcc3ea51cd11e60e346c1d113317f054393f1261a") },
  ]
}

resource "hcloud_zone_rrset" "wiro_world-metro-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "metro"
  type = "CNAME"
  records = [
    { value = "grebedoc.dev." },
  ]
}
resource "hcloud_zone_rrset" "wiro_world-gitpageschallenge_metro-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_git-pages-challenge.metro"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("471e5f0ed2b60d3ea21e00d58d53c6fcddf0578d066dfb126756b61a7a17391e") },
  ]
}

## Agnos

resource "hcloud_zone_rrset" "wiro_world-agnos_weirdrow_portal-aaaa" {
  zone = hcloud_zone.wiro_world.name
  name = "agnos.weird-row.portal"
  type = "AAAA"
  records = [
    { value = local.network.weird-row-v6-agnos },
  ]
  labels = {
    agnos = "",
  }
}

resource "hcloud_zone_rrset" "wiro_world-acme_challenge-ns" {
  zone = hcloud_zone.wiro_world.name
  name = "_acme-challenge"
  type = "NS"
  records = [
    { value = "agnos.weird-row.portal" },
  ]
  labels = {
    agnos = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-acme_challenge_net-ns" {
  zone = hcloud_zone.wiro_world.name
  name = "_acme-challenge.net"
  type = "NS"
  records = [
    { value = "agnos.weird-row.portal" },
  ]
  labels = {
    agnos = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-acme_challenge_pds-ns" {
  zone = hcloud_zone.wiro_world.name
  name = "_acme-challenge.pds"
  type = "NS"
  records = [
    { value = "agnos.weird-row.portal" },
  ]
  labels = {
    agnos = "",
  }
}

## Mail

resource "hcloud_zone_rrset" "wiro_world-tl-mx" {
  zone = hcloud_zone.wiro_world.name
  name = "@"
  type = "MX"
  records = [
    { value = "10 aspmx1.migadu.com." },
    { value = "20 aspmx2.migadu.com." },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-tl-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "@"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("hosted-email-verify=uxyn9qye") },
    { value = provider::hcloud::txt_record("v=spf1 include:spf.migadu.com -all") },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-dmarc-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_dmarc"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("v=DMARC1;p=quarantine;") },
  ]
  labels = {
    mail = "",
  }
}

resource "hcloud_zone_rrset" "wiro_world-key1_domainkey-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "key1._domainkey"
  type = "CNAME"
  records = [
    { value = "key1.wiro.world._domainkey.migadu.com." },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-key2_domainkey-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "key2._domainkey"
  type = "CNAME"
  records = [
    { value = "key2.wiro.world._domainkey.migadu.com." },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-key3_domainkey-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "key3._domainkey"
  type = "CNAME"
  records = [
    { value = "key3.wiro.world._domainkey.migadu.com." },
  ]
  labels = {
    mail = "",
  }
}

resource "hcloud_zone_rrset" "wiro_world-autoconfig-cname" {
  zone = hcloud_zone.wiro_world.name
  name = "autoconfig"
  type = "CNAME"
  records = [
    { value = "autoconfig.migadu.com." },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-imaps_tcp-srv" {
  zone = hcloud_zone.wiro_world.name
  name = "_imaps._tcp"
  type = "SRV"
  records = [
    { value = "0 1 993 imap.migadu.com" },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-submissions_tcp-srv" {
  zone = hcloud_zone.wiro_world.name
  name = "_submissions._tcp"
  type = "SRV"
  records = [
    { value = "0 1 465 smtp.migadu.com" },
  ]
  labels = {
    mail = "",
  }
}

resource "hcloud_zone_rrset" "wiro_world-send_services-mx" {
  zone = hcloud_zone.wiro_world.name
  name = "send.services"
  type = "MX"
  records = [
    { value = "10 feedback-smtp.eu-west-1.amazonses.com." },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-send_services-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "send.services"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("v=spf1 include:amazonses.com ~all") },
  ]
  labels = {
    mail = "",
  }
}
resource "hcloud_zone_rrset" "wiro_world-resend_domainkey_services-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "resend._domainkey.services"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDRtv2LsjWWf6UjdtD9Ri8J2kmm+mWRqlnH+pY18UnbYZ/Ia8X3tLFFIda7IjQQ7iEDmkVETDPG6uxszUnMaZZZGQtN+XyY290FfoEPX1Cyi7AYHJKK40pgylynxA0KGjp5+vO/+9nxtReCYmLZIIhJ9uxHyQXCPxLfzl+Cq0uxMwIDAQAB") },
  ]
  labels = {
    mail = "",
  }
}

## Identification

resource "hcloud_zone_rrset" "wiro_world-atproto-txt" {
  zone = hcloud_zone.wiro_world.name
  name = "_atproto"
  type = "TXT"
  records = [
    { value = provider::hcloud::txt_record("did=did:plc:xhgrjm4mcx3p5h3y6eino6ti") },
  ]
  labels = {
    atproto = "",
  }
}

## Reverse DNS

resource "hcloud_rdns" "v4-nbg1-primary" {
  primary_ip_id = hcloud_primary_ip.v4-nbg1-primary.id
  ip_address    = hcloud_primary_ip.v4-nbg1-primary.ip_address
  dns_ptr       = "weird-row.portal.wiro.world"
}
resource "hcloud_rdns" "v6-nbg1-primary" {
  primary_ip_id = hcloud_primary_ip.v6-nbg1-primary.id
  ip_address    = cidrhost(hcloud_primary_ip.v6-nbg1-primary.ip_network, 1)
  dns_ptr       = "weird-row.portal.wiro.world"
}
