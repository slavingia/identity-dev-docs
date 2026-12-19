---
title: OpenID Connect
lead: >
    [OpenID Connect](https://openid.net){:class="usa-link--external"} (OIDC) is a simple identity layer built on top of the OAuth 2.0 protocol. Login.gov supports [version 1.0](https://openid.net/specs/openid-connect-core-1_0.html){:class="usa-link--external"} of the specification and conforms to the [iGov Profile](https://openid.net/wg/igov){:class="usa-link--external"}.
sidenav:
  - text: Getting started
    href: "oidc/getting-started/"
  - text: Authorization
    href: "oidc/authorization/"
  - text: Token
    href: "oidc/token/"
  - text: User info
    href: "oidc/user-info/"
  - text: Certificates
    href: "oidc/certificates/"
  - text: Logout
    href: "oidc/logout/"
  - text: Gateways
    href: "oidc/gateways/"
    links:
      - text: How it works
        href: "#how-it-works"
      - text: What a gateway must do
        href: "#what-a-gateway-must-do"
      - text: Telling the site who signed in
        href: "#telling-the-site-who-signed-in"
      - text: Keeping it safe
        href: "#keeping-it-safe"
      - text: What a gateway does not do
        href: "#what-a-gateway-does-not-do"

---
{% capture no_endorsement %}
Login.gov does not provide, test or endorse a gateway. This page describes what one has to do to work with Login.gov. Choosing one and running it is up to you.
{% endcapture %}

{% capture content %}
## Gateways

Some sites cannot be changed to add sign-in. The software belongs to a vendor, or nobody is available to change it. A gateway can sign people in with Login.gov on the site's behalf. It is a reverse proxy, a load balancer or a content delivery network that sits in front of the site and carries out the OpenID Connect steps described in this guide, so the site does not have to.

### How it works

1. A person asks for a page. The gateway looks for its own session cookie.
2. If there is no session, the gateway sends the person to the [authorization endpoint](/oidc/authorization/).
3. Login.gov sends the person back to the gateway with a `code`.
4. The gateway exchanges the `code` at the [token endpoint](/oidc/token/), checks the `id_token`, and asks the [user info endpoint](/oidc/user-info/) for the attributes it needs.
5. The gateway starts its own session. It then passes the request on to the site with a header that says who is signed in.

In the Partner Portal you register the gateway, not the site. The redirect URI is an address on the site's own domain that the gateway answers itself, so the site never sees it.

### What a gateway must do

Many products can put a sign-in page in front of a site. Not all of them can do it with Login.gov. Check a product against this list before you choose it.

- **Authenticate with private_key_jwt or PKCE.** Login.gov does not accept a client secret. A product that can only be given a client ID and a client secret cannot connect to Login.gov by itself. See [Choosing an authentication method](/oidc/getting-started/#choosing-an-authentication-method).
- **Send every required parameter of the authorization request.** Two are easy to miss, because many products do not send them unless they are told to. `acr_values` asks for a [service level](/overview/#service-levels). `nonce` must be new for each sign-in and at least 22 characters long, and so must `state`. See [Request parameters](/oidc/authorization/#request-parameters).
- **Check what comes back.** The `state` must be the one the gateway sent to this browser. The `id_token` must be signed by Login.gov, must not have expired, and must carry the expected `iss`, `aud`, `nonce` and `acr`.
- **Find Login.gov's signing keys through auto-discovery**, and expect more than one. They change at least once a year. See [Certificates](/oidc/certificates/).
- **Sign out at Login.gov as well as at the gateway.** After ending its own session, the gateway sends the person to the [logout endpoint](/oidc/logout/#logout-request). Login.gov asks the person to confirm, and does not sign them out of other applications.

### Telling the site who signed in

The gateway adds a header to each request it passes on.

- **Send the `sub` value.** It is the person's UUID, and it is the value to keep in your records. An email address is not, because a person can have more than one on their Login.gov account.
- **Send only what the site needs**, and ask Login.gov only for those [attributes](/attributes/).
- **Sign what is sent, if the site can check a signature.** A short-lived JWT is one way. Someone who reaches the site another way cannot forge a signed value.

### Keeping it safe

A gateway moves the sign-in decision out of the site. The site then has to be able to trust what the gateway tells it.

- **The site must accept only requests that came through the gateway.** Anyone who can reach the site directly can write the header themselves. Close that path at the network, or have the site check a signed value from the gateway on every request.
- **The gateway must remove its own header names from every request that arrives**, before it adds its own.
- **Ask for sign-in on every path that is not listed as public.** A path that nobody listed should be closed, not open.
- **Keep signed-in pages out of shared caches.** A cached page can be served to the next person.
- **After sign-in, send the person only to an address on the same site.**
- **Protect the gateway's private key.** It signs in on the site's behalf. Follow the [Certificate Rotation Process](/production/#certificate-rotation-process) when you replace it.

### What a gateway does not do

- **It does not decide what a person may do.** It says who they are. The site, or rules on the gateway, still decide what each person can see and change.
- **It does not create an account in the site.** If the site keeps its own list of users, something has to match each `sub` to one of them.
- **It does not work for programs.** An API client cannot follow a redirect to a sign-in page, so the gateway should answer it with an error and not a redirect.
- **It does not replace testing.** Try the whole journey in the [sandbox](/testing/#using-the-sandbox) first: signing in, coming back to the page that was asked for, signing out, and trying to reach the site without going through the gateway.
{% endcapture %}

<div class="grid-row grid-gap">
  <div class="desktop:grid-col-8 mobile:grid-col-full">
    {% include alert.html content=no_endorsement %}
    {{ content | markdownify }}
  </div>
</div>
