---
title: Acting for someone
lead: >
  A proposal to let one person act for another at your agency, under a form you already use, with the signing done once at Login.gov. It is a draft for discussion. Nothing on this page is available in the sandbox or in production.
sidenav:
  - text: How it works
    href: "#how-it-works"
  - text: What you keep
    href: "#what-you-keep"
  - text: Your form as a template
    href: "#your-form-as-a-template"
  - text: Signing your requests
    href: "#signing-your-requests"
  - text: Listing representatives
    href: "#listing-representatives"
  - text: Recording an appointment
    href: "#recording-an-appointment"
  - text: When a representative arrives
    href: "#when-a-representative-arrives"
  - text: Checking at each use
    href: "#checking-at-each-use"
  - text: Ending an appointment
    href: "#ending-an-appointment"
  - text: What you are never sent
    href: "#what-you-are-never-sent"
  - text: Open questions
    href: "#open-questions"
---
{% capture proposal_warning %}
This page describes a proposal, not a feature. No part of it is available in the sandbox or in production, and no agency has agreed to it. A working sketch of the service, with tests and a longer write-up of the design, is in [a pull request at github.com/slavingia/gsa](https://github.com/slavingia/gsa/pull/65). The paths and examples below are that sketch’s.
{% endcapture %}

{% include alert.html content=proposal_warning alert_class="usa-alert--warning" %}

## How it works

Most agencies let one person act for another: a tax professional for a client, a veterans service organization for a veteran, a relative for a parent. Each agency has a form for it, and the forms ask the same things. Who is acting, what they may do, for which matters and until when. Then both sign.

Under this proposal the signing happens once, at Login.gov, and everything else stays with you.

1. You register the form you already use as a template.
2. A representative chooses from the template and gets a code. They hand the code to the person themselves. Nobody is looked up. It also runs the other way: the person starts, and hands the code to the representative.
3. The person enters the code in the Login.gov app. The app shows the request in your template’s words, with the representative’s verified name and what you list them as. The person can take things out, approve or decline.
4. Login.gov gives you a signed statement of what the two of them signed. It names both by the `sub` you already hold for each of them.
5. You record it in your own system, or refuse. Until you record it nobody can act.
6. The representative’s clients are a list in the Login.gov app. They choose one there and arrive at your ordinary application, on that person’s account, with a statement from Login.gov that says who is acting for whom.
7. Before you open anything for them, you ask Login.gov whether the appointment still stands.

Both people have to be verified, and each must have signed in to your agency at least once, so that you hold a `sub` for them.

## What you keep

- **Who may represent people before you, and as what.** You tell Login.gov whom you list, and you can take it back. Login.gov never sees a license number.
- **What your form allows and what it never allows.** Login.gov shows the person your template and adds nothing to it.
- **Your own record.** It stays the record of who acts for whom. Login.gov’s statement is evidence for it, not a replacement.
- **Everything in the person’s file,** and what a representative can see and do in your systems.

Login.gov would run the request, both signatures, the one list a person sees across agencies, and ending an appointment the moment the person asks.

## Your form as a template

You do not write code for your form. You describe it, and Login.gov reviews the description before anyone can use it.

| Field | What it says |
| --- | --- |
| `names` | Whether the form appoints a person or an organization you recognize. |
| `standing` | Whether only someone you list may be named. |
| `designations` | What you may list a representative as. |
| `declares` | Whether the representative signs too. |
| `acts` | What a representative may do. Some are fixed and some the person may add. |
| `never` | What the form never allows, whatever is chosen. |
| `matters` and `periods` | What can be named, and how far ahead. Each is chosen. “All years” is not a choice. |
| `pending` | How many days a request waits for an answer. |
| `replaces` and `keep` | What a new appointment does to earlier ones, and whether the person may keep them. |
| `records` | Whether anything takes effect before you record it. |
| `signature` | What you accept on this form today: `electronic`, `ink` or `notary`. |

A request can hold only choices from your template. There is no field for a message, so a request cannot carry words of the sender’s own. A form that needs ink or a notary cannot be completed this way, and Login.gov would not start a request on it.

## Signing your requests

Sign each request with the private key of your integration, the way you authenticate to the [token endpoint]({{ site.baseurl }}/oidc/token/) with `private_key_jwt`. Send the JWT as a bearer token.

* **iss** and **sub** (required)
  Your integration’s issuer.

* **aud** (required)
  The audience the service publishes.

* **exp** (required)
  No more than five minutes away.

* **jti** (required)
  At least 16 characters. Each one is accepted once.

The sketch signs with ES256. Login.gov integrations sign with RS256 today, so one of the two would change.

## Listing representatives

Tell Login.gov which of your forms a person may be named on, and as what. Send no forms to stop listing them.

```
PUT /v1/standing/{sub}
```

```json
{
  "forms": { "2848": "enrolled-agent" }
}
```

A request from someone you do not list is refused before it starts, so nobody receives a request under your form from a stranger. If you stop listing someone, their appointments stay in your records until someone ends them, and every check described under [Checking at each use](#checking-at-each-use) is refused.

## Recording an appointment

You hear of an appointment only after both people have signed. A request that is declined, cancelled or left to expire never reaches you.

```
GET /v1/appointments?state=pending
```

```json
{
  "id": "apt_afc72ef8e0324bfaa44ebbcd42b18a6a",
  "form": "2848",
  "state": "pending",
  "person": "70cfa550-132a-40d0-a3bb-baf7d807172a",
  "representative": "7fe29c50-f0bb-41a8-afa4-f4af57b13eb3",
  "organization": null,
  "as": "enrolled-agent",
  "acts": ["inspect", "represent"],
  "matters": ["income"],
  "periods": [2025],
  "until": null,
  "keep": false,
  "signed": {
    "person": "2026-12-19T13:24:58.050Z",
    "representative": "2026-12-19T13:24:58.040Z"
  },
  "record": null,
  "reason": null,
  "ended_by": null,
  "events": [{ "state": "pending", "at": "2026-12-19T13:24:58.050Z" }],
  "statement": "eyJhbGciOiJFUzI1NiIsInR5cCI6ImxvZ2luLWFwcG9pbnRtZW50K2p3dCJ9..."
}
```

`person` and `representative` are the `sub` values you received when each of them signed in to your agency. `statement` is a JWT signed by Login.gov that says the same thing. Check its signature and keep it in your file.

Record it, with your own reference. The person sees the reference, so it must not identify them.

```
POST /v1/appointments/{id}/record
```

```json
{
  "record": "CAF-2026-000123"
}
```

Or refuse it with one of these reasons. Both people are told the sentence Login.gov keeps for the code. You do not send words of your own.

| `reason` | What the two people read |
| --- | --- |
| `not_listed` | The agency does not list this representative for this form |
| `no_match` | The agency could not match this to a person in its records |
| `not_allowed` | The agency’s rules do not allow this appointment |
| `other` | The agency did not record it |

```
POST /v1/appointments/{id}/refuse
```

## When a representative arrives

A representative does not start at your site, and you do not need a list of their clients. The list is in the Login.gov app, because that is where the appointments are. They choose a person there and arrive at your ordinary application, on that person’s account.

They arrive with a statement signed by Login.gov. It is the JWT shown under [Checking at each use](#checking-at-each-use): the person is `sub`, the one who signed in is `act`, and `authorization_details` says what they may do.

{% capture sub_warning %}
In this statement `sub` is the person, not whoever signed in. An application that reads `sub` and ignores `act` will treat the representative as the person. So this is never the token of an ordinary sign-in. It has its own type, `login-acting+jwt`, and you would receive one only after telling Login.gov that your application shows who is acting.
{% endcapture %}

{% include alert.html content=sub_warning alert_class="usa-alert--warning" %}

Your application then has five things to do.

1. **Check the statement.** Its signature, that `aud` is you, that it has not expired, and that you have not seen its `jti` before. It lasts two minutes.
2. **Show who is acting, on every screen.** One banner at the top, with both names from your own records: “Dana Cruz is acting for Jordan Rivera.” Login.gov sends you identifiers and never a name.
3. **Open only what the form covers.** The acts, the matters and the years are in `authorization_details`. What your form never allows should not be offered at all.
4. **Write both in your own log.** Who acted, and for whom.
5. **Ask again before each thing you open,** as described next.

This is the application the person already uses, with a banner. You do not need a second one for representatives.

In the sketch the statement arrives in the address of the page. In practice it would be the sign-in itself, with these claims in the token you asked Login.gov for.

## Checking at each use

Before you open something for a representative, ask Login.gov whether the appointment stands at that moment. Send the `sub` of whoever is acting.

```
POST /v1/appointments/{id}/acting
```

```json
{
  "representative": "7fe29c50-f0bb-41a8-afa4-f4af57b13eb3"
}
```

If it stands, the answer is a JWT that expires in two minutes. Its claims follow [RFC 8693](https://www.rfc-editor.org/rfc/rfc8693){:class="usa-link--external"} and [RFC 9396](https://www.rfc-editor.org/rfc/rfc9396){:class="usa-link--external"}: the person is `sub`, the one acting is `act`, and what they may do is `authorization_details`.

```json
{
  "iss": "login-delegate",
  "aud": "irs",
  "iat": 1797686698,
  "exp": 1797686818,
  "jti": "51cbf69a-0697-465f-ae96-c3700edf469c",
  "appointment": "apt_afc72ef8e0324bfaa44ebbcd42b18a6a",
  "sub": "70cfa550-132a-40d0-a3bb-baf7d807172a",
  "act": {
    "sub": "7fe29c50-f0bb-41a8-afa4-f4af57b13eb3",
    "as": "enrolled-agent"
  },
  "authorization_details": [
    {
      "type": "representation",
      "form": "irs/2848",
      "actions": ["inspect", "represent"],
      "matters": ["income"],
      "periods": [2025],
      "until": null
    }
  ],
  "signed": {
    "person": "2026-12-19T13:24:58.050Z",
    "representative": "2026-12-19T13:24:58.040Z"
  },
  "record": "CAF-2026-000123"
}
```

The request is refused if the person has ended the appointment, the representative has withdrawn, you have ended it, its term has run out, you no longer list the representative, or the person appointed someone else. Do not rely on an answer for longer than it lasts.

The person sees each of these checks in the Login.gov app: when it happened and who was acting.

## Ending an appointment

The person can end an appointment in the Login.gov app at any time, and the representative can withdraw. Either takes effect at once, and your next check is refused.

You can end one for your own reasons.

```
POST /v1/appointments/{id}/end
```

| `reason` | What the two people read |
| --- | --- |
| `standing_ended` | The agency no longer lists this representative |
| `record_ended` | The agency ended it in its own records |
| `other` | The agency ended it |

## What you are never sent

- A name. You are sent the `sub` values you already hold.
- Anything about a request before both people have signed it, including who declined one.
- Anything the two people hold at another agency. Each agency has different `sub` values for the same two people.

## Open questions

These are not settled, and some of them are for counsel at each agency.

- Whether an approval made at Login.gov is a signature your agency can accept on its form.
- What Login.gov may know about an appointment under the laws that protect your records, and whose record an appointment is.
- Whether a state that asks for ink or a notary on its form would accept two verified people approving on their own phones.
- Who reviews a template, and what happens to appointments made under one when the form is revised.
- Businesses, guardians, fiduciaries and a firm’s own staff, none of which the sketch covers.
