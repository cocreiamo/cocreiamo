---
layout: page.njk
title: Informativa privacy
description: "Come questo sito tratta i dati: osservabilità del frontend con Grafana Faro, nessun tracciamento."
alt: /privacy-notice/
---

Questo sito non usa strumenti di analisi, pubblicità o tracciamento e non ha moduli di accesso o di contatto. Esegue però un componente tecnico: Grafana Faro, uno strumento di osservabilità del frontend che ci avvisa quando una pagina è lenta o non funziona.

## Cosa raccoglie Grafana Faro

- un identificativo di sessione casuale, conservato nel `sessionStorage` del tuo browser, che termina quando chiudi la scheda (nessun cookie, nessun identificativo utente, nessuna memorizzazione persistente);
- lo user agent del browser (nome, versione e sistema operativo);
- l'indirizzo della pagina, senza query string né frammento;
- gli errori JavaScript e le misure di prestazione della pagina (web vitals).

## Dove vanno i dati e per quanto tempo

I dati sono inviati a `faro.cocreiamo.com`, che funziona sui nostri server. Non sono inviati a terzi né a fornitori di analisi. I log sono conservati 30 giorni <!-- retention:loki --> e le tracce 14 giorni <!-- retention:tempo -->, poi cancellati automaticamente. I dati personali che potrebbero comparirvi (indirizzi email, indirizzi IP, numeri di telefono, token) sono oscurati prima della conservazione.

## Finalità e base giuridica

Individuare e correggere errori e mantenere il sito sicuro e affidabile. La base giuridica è il nostro legittimo interesse (art. 6, par. 1, lett. f GDPR). Puoi opporti in qualsiasi momento scrivendo all'indirizzo qui sotto.

## Email

Se ci scrivi via email, il tuo messaggio serve solo a risponderti e non viene condiviso con terzi.

## Titolare del trattamento

Cocreiamo di Bilotta Francesco, Italia, [info@cocreiamo.com](mailto:info@cocreiamo.com).
