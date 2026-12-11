// The catalog internet.nl website and mail tests and MDN HTTP Observatory tests: its own items and numbering, each mapped to one control.
// Migrated from the readiness checklists and the triage approved on 2026-12-09; edited as code from now on.
package compliance

catalogs: {
	"internet-nl-and-observatory": {
		"name":    "internet.nl website and mail tests and MDN HTTP Observatory tests"
		"version": "internet.nl v1.12.1 tests, MDN HTTP Observatory algorithm version 4"
		"read":    "2026-12-09"
		"items": {
			"INL-WEB-IPV6-ns_aaaa": {
				"title":   "The name servers of the domain have IPv6 addresses"
				"level":   "web-ipv6"
				"control": "served-domains-pass-the-internet-nl-website-test"
			}
			"INL-WEB-IPV6-ns_reach": {
				"title":   "The name servers are reachable over IPv6"
				"level":   "web-ipv6"
				"control": "served-domains-pass-the-internet-nl-website-test"
			}
			"INL-WEB-IPV6-web_aaaa": {
				"title":   "The web server has an IPv6 address"
				"level":   "web-ipv6"
				"control": "served-domains-pass-the-internet-nl-website-test"
			}
			"INL-WEB-IPV6-web_reach": {
				"title":   "The web server is reachable over IPv6"
				"level":   "web-ipv6"
				"control": "served-domains-pass-the-internet-nl-website-test"
			}
			"INL-WEB-IPV6-web_ipv46": {
				"title":   "The IPv6 and IPv4 sites serve the same content"
				"level":   "web-ipv6"
				"control": "served-domains-pass-the-internet-nl-website-test"
			}
			"INL-WEB-DNSSEC-dnssec_exists": {
				"title":   "The domain is signed with DNSSEC"
				"level":   "web-dnssec"
				"control": "every-served-zone-is-dnssec-signed"
			}
			"INL-WEB-DNSSEC-dnssec_valid": {
				"title":   "The DNSSEC signature is valid"
				"level":   "web-dnssec"
				"control": "every-served-zone-is-dnssec-signed"
			}
			"INL-WEB-TLS-https_exists": {
				"title":   "The site is available over HTTPS"
				"level":   "web-tls"
				"control": "served-domains-pass-the-internet-nl-website-test"
			}
			"INL-WEB-TLS-https_forced": {
				"title":   "HTTP requests are redirected to HTTPS"
				"level":   "web-tls"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-https_hsts": {
				"title":   "HSTS is sent with a long enough lifetime"
				"level":   "web-tls"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-http_compression": {
				"title":   "HTTP compression is off on secure connections"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-fs_params": {
				"title":   "Key exchange uses secure forward-secrecy parameters"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-tls_ciphers": {
				"title":   "Only secure cipher suites are offered"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-tls_cipher_order": {
				"title":   "Cipher suites are offered in a good order of preference"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-tls_version": {
				"title":   "Only secure TLS versions are offered"
				"level":   "web-tls"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-tls_compression": {
				"title":   "TLS compression is off"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-renegotiation_secure": {
				"title":   "Secure renegotiation is supported"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-renegotiation_client": {
				"title":   "Client-initiated renegotiation is refused"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-cert_trust": {
				"title":   "The certificate chains to a trusted authority"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-cert_pubkey": {
				"title":   "The certificate public key is strong enough"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-cert_signature": {
				"title":   "The certificate signature algorithm is secure"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-cert_hostmatch": {
				"title":   "The certificate matches the host name"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-web_caa": {
				"title":   "A CAA record limits which authorities may issue certificates"
				"level":   "web-tls"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-dane_exists": {
				"title":   "DANE records exist"
				"level":   "web-tls"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-dane_valid": {
				"title":   "DANE records are valid"
				"level":   "web-tls"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"INL-WEB-TLS-zero_rtt": {
				"title":   "TLS 0-RTT is not accepted"
				"level":   "web-tls"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-ocsp_stapling": {
				"title":   "OCSP stapling is enabled"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-kex_hash_func": {
				"title":   "The key exchange hash function is secure"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-extended_master_secret": {
				"title":   "The extended master secret is used"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-TLS-pq_kex_support": {
				"title":   "Post-quantum hybrid key exchange is supported"
				"level":   "web-tls"
				"control": "every-public-hostname-passes-the-weekly-tls-scan"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-APPSECPRIV-http_x_frame": {
				"title":   "X-Frame-Options or an equivalent limits framing"
				"level":   "web-appsecpriv"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "private-monorepo"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-APPSECPRIV-http_referrer_policy": {
				"title":   "A referrer policy is sent"
				"level":   "web-appsecpriv"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-APPSECPRIV-http_csp": {
				"title":   "A Content-Security-Policy is sent"
				"level":   "web-appsecpriv"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-APPSECPRIV-http_x_content_type": {
				"title":   "X-Content-Type-Options nosniff is sent"
				"level":   "web-appsecpriv"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-APPSECPRIV-http_securitytxt": {
				"title":   "A security.txt file is published"
				"level":   "web-appsecpriv"
				"control": "every-security-policy-names-private-reporting"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-RPKI-web_rpki_exists": {
				"title":   "Routes of the web server addresses have RPKI records"
				"level":   "web-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-RPKI-web_rpki_valid": {
				"title":   "Those RPKI records are valid"
				"level":   "web-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-RPKI-ns_rpki_exists": {
				"title":   "Routes of the name server addresses have RPKI records"
				"level":   "web-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-WEB-RPKI-ns_rpki_valid": {
				"title":   "Those RPKI records are valid"
				"level":   "web-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"INL-MAIL-IPV6-ns_aaaa": {
				"title":   "The name servers of the domain have IPv6 addresses"
				"level":   "mail-ipv6"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-IPV6-ns_reach": {
				"title":   "The name servers are reachable over IPv6"
				"level":   "mail-ipv6"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-IPV6-mx_aaaa": {
				"title":   "The mail servers have IPv6 addresses"
				"level":   "mail-ipv6"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-IPV6-mx_reach": {
				"title":   "The mail servers are reachable over IPv6"
				"level":   "mail-ipv6"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-DNSSEC-dnssec_exists": {
				"title":   "The domain is signed with DNSSEC"
				"level":   "mail-dnssec"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-DNSSEC-dnssec_valid": {
				"title":   "The DNSSEC signature is valid"
				"level":   "mail-dnssec"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-DNSSEC-dnssec_mx_exists": {
				"title":   "The mail server domains are signed with DNSSEC"
				"level":   "mail-dnssec"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-DNSSEC-dnssec_mx_valid": {
				"title":   "Their DNSSEC signatures are valid"
				"level":   "mail-dnssec"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-AUTH-dmarc": {
				"title":   "A DMARC record exists"
				"level":   "mail-auth"
				"control": "every-mail-domain-publishes-spf-dkim-and-an-enforcing-dmarc-policy"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-AUTH-dmarc_policy": {
				"title":   "The DMARC policy is strict enough"
				"level":   "mail-auth"
				"control": "every-mail-domain-publishes-spf-dkim-and-an-enforcing-dmarc-policy"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-AUTH-dkim": {
				"title":   "DKIM signing is in place"
				"level":   "mail-auth"
				"control": "every-mail-domain-publishes-spf-dkim-and-an-enforcing-dmarc-policy"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-AUTH-spf": {
				"title":   "An SPF record exists"
				"level":   "mail-auth"
				"control": "every-mail-domain-publishes-spf-dkim-and-an-enforcing-dmarc-policy"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-AUTH-spf_policy": {
				"title":   "The SPF policy is strict enough"
				"level":   "mail-auth"
				"control": "every-mail-domain-publishes-spf-dkim-and-an-enforcing-dmarc-policy"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-starttls_exists": {
				"title":   "Mail servers offer STARTTLS"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-fs_params": {
				"title":   "Key exchange uses secure forward-secrecy parameters"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-tls_ciphers": {
				"title":   "Only secure cipher suites are offered"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-tls_cipher_order": {
				"title":   "Cipher suites are offered in a good order of preference"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-tls_version": {
				"title":   "Only secure TLS versions are offered"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-tls_compression": {
				"title":   "TLS compression is off"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-renegotiation_secure": {
				"title":   "Secure renegotiation is supported"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-renegotiation_client": {
				"title":   "Client-initiated renegotiation is refused"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-cert_trust": {
				"title":   "The certificate chains to a trusted authority"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-cert_pubkey": {
				"title":   "The certificate public key is strong enough"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-cert_signature": {
				"title":   "The certificate signature algorithm is secure"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-cert_hostmatch": {
				"title":   "The certificate matches the host name"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-mail_caa": {
				"title":   "A CAA record limits which authorities may issue certificates"
				"level":   "mail-tls"
				"control": "every-zone-is-dnssec-signed-and-restricts-certificate-issuance"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-dane_exists": {
				"title":   "DANE records exist"
				"level":   "mail-tls"
				"control": "inbound-mail-transport-security-is-enforced-by-mta-sts"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-dane_valid": {
				"title":   "DANE records are valid"
				"level":   "mail-tls"
				"control": "inbound-mail-transport-security-is-enforced-by-mta-sts"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-dane_rollover": {
				"title":   "DANE key rollover follows the safe procedure"
				"level":   "mail-tls"
				"control": "inbound-mail-transport-security-is-enforced-by-mta-sts"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-zero_rtt": {
				"title":   "TLS 0-RTT is not accepted"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-kex_hash_func": {
				"title":   "The key exchange hash function is secure"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-extended_master_secret": {
				"title":   "The extended master secret is used"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-TLS-pq_kex_support": {
				"title":   "Post-quantum hybrid key exchange is supported"
				"level":   "mail-tls"
				"control": "every-mail-server-of-ours-passes-the-mail-tls-scan"
				"narrows": {
					"all": [
						{
							"component": "organization"
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-RPKI-mail_rpki_exists": {
				"title":   "Routes of the mail server addresses have RPKI records"
				"level":   "mail-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-RPKI-mail_rpki_valid": {
				"title":   "Those RPKI records are valid"
				"level":   "mail-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-RPKI-ns_rpki_exists": {
				"title":   "Routes of the name server addresses have RPKI records"
				"level":   "mail-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-RPKI-ns_rpki_valid": {
				"title":   "Those RPKI records are valid"
				"level":   "mail-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
								{
									"component": "public-monorepo"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-RPKI-mail_mx_ns_rpki_exists": {
				"title":   "Routes of the name servers of the mail domains have RPKI records"
				"level":   "mail-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"INL-MAIL-RPKI-mail_mx_ns_rpki_valid": {
				"title":   "Those RPKI records are valid"
				"level":   "mail-rpki"
				"control": "public-names-are-reachable-over-ipv6-and-rpki-covered-routes"
				"narrows": {
					"all": [
						{
							"any": [
								{
									"component": "client-site"
								},
								{
									"component": "organization"
								},
							]
						},
						{
							"fact": "receives-mail-on-own-domain"
						},
					]
				}
			}
			"MOZ-csp": {
				"title":   "A Content-Security-Policy restricts what the page can load"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"MOZ-cookies": {
				"title":   "Cookies carry Secure, HttpOnly and SameSite as fits"
				"level":   "observatory-test"
				"control": "a-cookie-a-site-sets-carries-the-agreed-attributes-or-none-is-set"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"MOZ-cors": {
				"title":   "Cross-origin resource sharing is not left open"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"MOZ-redirection": {
				"title":   "HTTP redirects to HTTPS on the same host first"
				"level":   "observatory-test"
				"control": "every-served-zone-enforces-https-hsts-and-modern-tls-from-code"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"MOZ-referrer-policy": {
				"title":   "A referrer policy is sent"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"MOZ-hsts": {
				"title":   "Strict-Transport-Security is sent with a long lifetime"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"MOZ-sri": {
				"title":   "External scripts and styles carry subresource integrity"
				"level":   "observatory-test"
				"control": "client-side-assets-are-self-hosted-or-integrity-checked-and-sensitive-data-reaches-only"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"MOZ-x-content-type-options": {
				"title":   "X-Content-Type-Options nosniff is sent"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"MOZ-x-frame-options": {
				"title":   "Framing is restricted"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"MOZ-coep": {
				"title":   "Cross-Origin-Embedder-Policy is sent"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"component": "public-monorepo"
				}
			}
			"MOZ-coop": {
				"title":   "Cross-Origin-Opener-Policy is sent"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
			"MOZ-corp": {
				"title":   "Cross-Origin-Resource-Policy is sent"
				"level":   "observatory-test"
				"control": "every-response-carries-security-headers"
				"narrows": {
					"any": [
						{
							"component": "client-site"
						},
						{
							"component": "public-monorepo"
						},
					]
				}
			}
		}
	}
}
