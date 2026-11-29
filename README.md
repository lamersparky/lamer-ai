# Lamer AI

> **A native KDE desktop interface for locally hosted AI, built for the Domain of Lamer.**

Lamer AI is a native desktop application designed to bring locally running large language models into a custom KDE desktop experience. Built around a locally hosted `llama-server`, Lamer AI combines a lightweight desktop interface with experimental document-processing and creative-writing workflows.

The first release is being developed and tested specifically for **Ubuntu KDE Plasma**.

---

## Current Release

**Version:** 0.4.0  
**Platform:** Ubuntu KDE Plasma  
**AI Backend:** Locally compiled `llama-server` (llama.cpp)  
**Status:** Experimental — Initial Release Preview

## Features

- **Native KDE Integration** — Custom desktop interface with system-tray integration.
- **Custom Interface** — Frameless, movable, resizable desktop window with a custom-designed interface.
- **Local AI Backend** — Connects to a locally compiled `llama-server` built from llama.cpp.
- **Model Selection** — Select and work with locally hosted models.
- **Plain-Text Attachments** — Attach text files directly to normal conversations.
- **KJV Scanner** — Incrementally processes large text collections, preserving source lines and saving completed responses.
- **Will Storyteller** — Transforms collections of text files into independent AI-generated fictional stories using customizable instructions, configurable batching, and incremental output preservation.
- **Data-Safety Features** — Source files remain read-only, completed results are saved progressively, and existing output files require confirmation before replacement.

## Development Environment

The initial release is being developed and tested on the following hardware and software configuration:

| Component | Specification |
|---|---|
| Operating System | Ubuntu 26.04 LTS — Resolute Raccoon |
| Desktop Environment | KDE Plasma |
| Display System | Wayland |
| Processor | Intel Core i5-1035G1 |
| CPU Configuration | 4 Cores / 8 Threads |
| Memory | 16 GB RAM |
| Graphics | Intel UHD Graphics |
| Storage | 256 GB NVMe SSD |
| AI Runtime | llama.cpp |
| AI Server | Personally compiled `llama-server` |

This configuration represents the primary development and testing environment. Compatibility with other Linux distributions, desktop environments, hardware configurations, and AI backends has not yet been established.

## Local AI Architecture

Lamer AI utilizes a locally compiled `llama-server` rather than depending on a remotely hosted AI service.

The AI backend is managed locally, allowing the desktop application to communicate with locally hosted models through the llama.cpp server interface.

The goal is to keep AI processing within the user's own environment while providing a convenient desktop interface for conversation, document processing, and creative workflows.

## Project Status

Lamer AI is actively being developed.

Version 0.4.0 introduces the initial functional implementation of the KJV Scanner and Will Storyteller plugins, alongside the application's existing chat interface and local AI backend integration.

This repository currently serves as a project introduction and development preview.

**Source code is not being released at this time.**

Additional development, testing, and refinement will take place before any potential public source-code release.

---

*Built for the Domain of Lamer.*
