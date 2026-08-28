# 19. How ChatGPT Works (33 LLM Concepts)

**Source:** [Everything You Need to Know to Understand How LLMs Like ChatGPT Actually Work](https://newsletter.systemdesign.one/p/llm-concepts) - Neo Kim & Louis-François Bouchard, #97, Nov 2025
**Coverage:** Full article, free. The longest piece in the collection.

A vocabulary guide, not an architecture piece. No maths. The value is in having precise definitions for terms that get used loosely.

## Where LLMs sit

**AI** -> **ML** (learns from data, not hard-coded rules) -> **DL** (learns patterns from huge numbers of examples) -> (**NLP** = the human-language branch) -> **Generative AI** (creates content rather than predicts) -> **LLMs** (deep learning models specialized in text generation).

## What an LLM is

A powerful autocomplete answering one question repeatedly: **"given this sequence of text, what is the most probable next token?"**

Ask "What is fine-tuning?" and it does not know the answer. It predicts "Fine-tuning", then "is", then "the", one token at a time, until a full sentence exists.

**Large** = billions of parameters, trained on massive text. **Language** = specialized for human language. **Model** = a mathematical representation of learned patterns.

---

## The machinery (1-4)

**1. Token** - the smallest chunk the model works with: a whole word (`hello`), a word part (`runn` + `ing`), or punctuation (`?`). A **tokenizer** splits text into tokens then swaps each for an ID: `["What"]["is"]["fine"]["-"]["tuning"]["?"]` -> `[1023, 318, 5621, 12, 90177, 30]`.

**2. Embeddings** - token IDs are arbitrary labels; the ID for "cat" has no relation to "kitten". An **embedding** is a vector representing a token's *meaning*, placing it on a map where similar words sit close together. The distance and direction from "king" to "queen" matches "man" to "woman". This is also why searching "cars" surfaces documents about "automobiles".

**3. Latent space** - the vast mathematical map where all embeddings live. During training the model organizes concepts so positions and distances encode real-world relationships.

**4. Parameters** - billions of adjustable internal variables. Not a database of facts. Picture a massive wall of knobs, initially random; every wrong prediction nudges some dials. The final configuration encodes language patterns, concept connections, and general knowledge.

## Training (5-7)

**5. Pre-training** - expose the model to a massive dataset of internet text and code with one objective: predict the next token. Check each guess against the real token, tweak parameters slightly, repeat trillions of times. Produces a **pattern-matching engine**, not understanding.

**6. Base model vs instruct model** - a freshly pre-trained model is a **base model**: vast knowledge, not a helpful assistant. Ask a raw base model "What is RAG?" and it may just continue the sentence. An **instruct model** has had extra training on instruction-and-answer pairs. This teaches it **how to behave**, not new facts. ChatGPT and Claude are instruct models.

**7. Fine-tuning** - further training on a smaller, high-quality, task-specific dataset (a few thousand curated examples rather than the whole internet). GitHub Copilot is a base model fine-tuned on billions of lines of open-source code. It does not "know more" about programming; it is better **aligned** with real code patterns.

## Shaping behavior (8-9)

**8. Alignment** - making the model **helpful, honest, and harmless**. A raw internet-trained model may be technically correct but confusing, or repeat stereotypes. Alignment shapes how it responds; it adds no facts.

**9. RLHF** - the technique for achieving alignment:
1. **Humans rank answers** - the model generates several responses, humans rank them best to worst
2. **Train a judge** - the rankings train a separate **reward model** that predicts how a human would rate any answer
3. **Learn from the judge** - the LLM generates again, the reward model scores, parameters are nudged toward higher-scoring responses

## Interaction (10-13)

**10. Prompt (system vs user)** - the **system prompt** sets role and limits, persistent across the interaction ("You are a helpful assistant..."). The **user prompt** is the immediate question. System says *how to behave*, user says *what to do*.

**11. Context window** - the maximum number of tokens the model can see at once, including the system prompt, the full conversation history, and the response being generated. Nothing outside it exists to the model. Long chats force the app to truncate history, usually dropping the oldest messages.

**12. Zero-shot vs few-shot** - **zero-shot** gives an instruction with no examples, relying on the model's aligned ability. **Few-shot** includes a few examples of the desired output in the prompt, which is how you control format and style reliably (e.g. "always three bullet points").

**13. Reasoning & Chain-of-Thought** - for multi-step questions, adding "let's think step by step" makes the model produce a logical chain rather than jumping to an answer, substantially improving accuracy. Newer reasoning-focused models build this in and generate their own internal thought process without prompting.

## Runtime (14-16)

**14. Inference** - a trained model generating output. Watching an answer appear word by word *is* inference: predict the most probable next token, append it, repeat, until an end-of-sequence token or the max length.

**15. Latency** - measured in two parts:
- **Time-to-first-token (TTFT)** - how long until the first piece appears. Low TTFT signals the assistant is working.
- **Time-between-tokens** - the model's effective "typing speed".

**16. Temperature** - randomness in token selection. **Deterministic** output (temperature ~0.0) always picks the single most probable token, so identical input gives identical output - ideal for factual definitions. **Stochastic** output (higher temperature) samples from a wider range, giving varied answers - useful for "explain it another way".

## Architectures and extensions (17-20)

**17. Grounding** - forcing output to be based only on a verifiable external source we provide. A grounded system should say it does not know rather than guess.

**18. RAG (Retrieval-Augmented Generation)** - how grounding is implemented in real time, in three steps:
- **Retrieve** - search trusted documents or the web for relevant snippets
- **Augment** - add those snippets to the prompt as a cheat sheet
- **Generate** - instruct the LLM to answer based **only** on the retrieved evidence

Perplexity AI is the canonical example.

**19. Workflow vs agent** - a **workflow** is a fixed, developer-defined sequence of steps with the LLM as a component (RAG is always Retrieve -> Augment -> Generate). Highly reliable and controllable. An **agent** puts the LLM in charge: given a goal and a set of tools, it dynamically plans which tools to use in what order. More flexible, less predictable.

**20. Agentic AI** - systems that plan and execute multi-step tasks autonomously. Instead of answering "What is fine-tuning?", an agentic assistant handles "Create a study guide on fine-tuning" - searching, extracting concepts, and structuring a summary without further input. Examples cited: Gemini/OpenAI/Perplexity Deep Research, Claude Code, Microsoft Copilot Agent Mode.

## Model choices (21-25)

**21. Proprietary vs open-weight vs open-source**
- **Proprietary** (GPT-5) - paid service, internals hidden, easiest to integrate
- **Open-weight** (Llama, Mistral, Gemma) - weights public, but training data and methods private and licenses may restrict. Transparency and self-hosting with near-frontier performance.
- **Open-source** - weights *plus* training code, data, and methods under permissive licenses. Maximum control and reproducibility, usually behind on raw performance.

**22. API** - how your application talks to the model. Your code does not run the LLM; it sends a request to the provider's servers. Analogy: a food delivery app does not cook, it forwards your order.

**23. SLM (Small Language Model)** - typically under 15B parameters, built to excel at specific tasks. Fast, cheap, runs on a laptop or phone (Phi-3, Mistral 7B). Enables private on-device chat, offline assistants, and lower cost.

**24. Modality & multimodality** - a **modality** is a type of input. A text-only model cannot read your uploaded chart. **Multimodal** models take text, images, and audio together. Separately, image generation often pairs an LLM with a **diffusion model** that starts from noise and de-noises toward a picture guided by text (Stable Diffusion, Midjourney, DALL-E). Modular (LLM + external tool) is flexible; natively multimodal is more seamless.

**25. Reasoning models** - a newer class built for multi-step problem solving. They take time to "jot notes" before answering, which helps with comparing options, following rules, simple maths, and explain-then-decide questions. Slower and more expensive; compact instruct models remain better for quick definitions and short rewrites.

## Measuring performance (26-28)

**26. Benchmarks** - standardized tests comparing raw capability: general knowledge (MMLU), coding (HumanEval), logical reasoning (BBH). **Task-specific** - the best coding model may be poor at summarization. Leaderboards: Hugging Face Open LLM Leaderboard, Chatbot Arena (LMSYS).

**27. Metrics** - a high benchmark score does not mean the model works in *your* application. Weak prompts, bad retrieval, or unclear outputs still produce bad answers. For a RAG system:
- **Faithfulness** - does the answer stick only to the retrieved documents? (measures hallucination control)
- **Answer relevance** - does it address the actual question? (measures retrieval and grounding quality)

Metrics move you from "is this model good?" to "is this system good for our users?"

**28. LLM-as-judge** - manual evaluation does not scale. Give a strong model the original prompt, the candidate response, and a rubric based on your metrics; it returns a score and explanation. Labs use GPT-5 or Claude Opus as judges for faithfulness, reasoning, and style.

## Failure modes (29-33)

**29. Hallucination** - confidently generating false information. The model predicts likely next words, it does not check facts. Invented citations to non-existent papers, fabricated court cases, wrong biographical details. **The danger is the persuasiveness, not just the wrongness.**

**30. Poor mathematical and logical reasoning** - fluent but not built for strict logic or calculation. Mimics mathematical expressions without a solver's reliability. Correct first step, then drift, then an inconsistent conclusion. Risky for financial modeling, scientific analysis, and debugging unless paired with tools.

**31. Inherited bias** - internet training data contains stereotypes. Documented biased outcomes in job recommendations, sentiment analysis, image generation. Note the article's nuance: bias is a *tendency in how the model responds*, and deliberate biasing can be useful (a patient, supportive tone in customer service).

**32. Knowledge cutoff** - knowledge frozen at the training date. GPT-3.5 could not answer questions about events after 2021, including the launch of ChatGPT itself. Unreliable for current events, new research, and company-specific knowledge.

**33. Guardrails / safety filters** - screen both user input and model output against defined rules. What turns a raw language model into something usable professionally.

## Matching fixes to failures

| Failure | Primary fix | Cost |
|---|---|---|
| Hallucination | Grounding via RAG | Needs a strong knowledge base |
| Poor reasoning | Tools (calculators, code interpreters), structured workflows; model as **router** delegating subtasks | Higher latency, more complex system |
| Bias | RLHF, system prompts, guardrails | Ongoing tuning; can also be shaped deliberately |
| Knowledge cutoff | RAG, fine-tuning on newer data, live web search | Each trades freshness vs accuracy vs privacy vs cost |
| Unsafe output | Guardrails (static rules + dynamic monitoring) | Flexibility vs safety balance |

> The real challenge lies in deciding which combination of techniques makes sense for a specific context. A financial assistant, a medical chatbot, and an educational tutor each need different mixes.

## Takeaways

1. **LLMs are advanced pattern-matchers, not sources of truth.** Every failure mode in the list follows from that one fact.
2. Base -> instruct is about *behavior*, fine-tuning is about *alignment to a domain*, RAG is about *facts*. Three different problems, three different tools, routinely confused.
3. Grounding via RAG is the primary hallucination fix, but it inherits the quality of your knowledge base. Garbage retrieval, garbage answer.
4. Benchmarks measure the model; metrics measure your system. You need both, and the second one matters more.
5. Workflow vs agent is a control/flexibility dial, not a maturity ladder. Fixed pipelines are the right answer whenever predictability matters more than adaptability.
