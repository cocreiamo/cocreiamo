---
layout: page.njk
title: Privacy notice
description: How Cocreiamo handles personal data on this website.
alt: /it/informativa-privacy/
permalink: /privacy-notice/
---

This website uses no analytics, no advertising and no tracking scripts, and it has no login or contact forms. It does run one technical component: Grafana Faro, a frontend observability tool that tells us when a page is slow or broken.

## What Grafana Faro collects

- a random session identifier, kept in your browser's `sessionStorage`, which ends when you close the tab (no cookie, no user identifier, no persistent storage);
- your browser's user agent (browser name, version and operating system);
- the address of the page, without query string or fragment;
- JavaScript errors and page performance measurements (web vitals).

## Where it goes and for how long

The data is sent to `faro.cocreiamo.com`, which runs on our own servers. It is not sent to any third party or analytics provider. Logs are kept for 30 days <!-- retention:loki --> and traces for 14 days <!-- retention:tempo -->, then deleted automatically. Personal data that may appear in them (email addresses, IP addresses, telephone numbers, tokens) is masked before it is stored.

## Purpose and legal basis

Detecting and fixing errors and keeping the site secure and reliable. The legal basis is our legitimate interest (Article 6(1)(f) GDPR). You can object at any time by writing to the address below.

## Email

If you write to us by email, your message is used solely to reply to you and is not shared with third parties.

## Controller

The data controller is Cocreiamo di Bilotta Francesco, Italy, reachable at [info@cocreiamo.com](mailto:info@cocreiamo.com).
