# AppOnDeviceAI

Intended reusable boundaries for on-device AI capabilities.

## Overview

This page describes intended scope only. Before adoption, confirm actual frameworks, public APIs, supported tasks, availability, session lifetime, fallback, and behavior against the exact selected revision.

The consumer owns prompts, model/provider choice, input privacy, output validation, evaluation, and fallback UX. Structured output does not prove accuracy. Model output does not authorize actions, and local-model unavailability does not authorize cloud transmission.

## Availability and state

Check current model, framework, locale, and language availability for the selected runtime. Bound prompt/history/context and generated output. Keep model session state within its intended consumer/request scope, support runtime cancellation, and validate generated results before use.

## Resource and privacy

Treat prompts, user input, model output, and diagnostics as sensitive. Exclude secrets and unnecessary data. Assess model compatibility, memory, storage, latency, thermal load, and battery impact before product claims. Downloaded artifact policy remains consumer-owned.
