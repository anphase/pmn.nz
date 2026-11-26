---
layout: page
title: Home
permalink: /
image: /public/apple-touch-icon-144-precomposed.png
twitter:
  card: summary
description: PMN is my notebook for essays, technical notes, books I’ve read and experiments.
---

<section class="home-intro">
  <p class="eyebrow">Panashe's Panache Panacea</p>
  <h1>Scattered thoughts, useful patterns, books, and experiments.</h1>
  <p>PMN is my workshop for reading notes, essays, fragments, lab ideas, and half-polished things still worth keeping.</p>
  <p>For my profile, selected work, and contact details, visit <a href="https://panashe.nz">panashe.nz</a>.</p>
</section>

{% assign latest_post = site.posts.first %}
{% if latest_post %}
  <section class="latest-post">
    <div class="section-heading">
      <p class="eyebrow">Latest</p>
      <h2>Recent writing</h2>
    </div>
    <article class="post-card featured">
      <div class="post-meta">{{ latest_post.date | date: "%B %-d, %Y" }}</div>
      <h3><a href="{{ latest_post.url | relative_url }}">{{ latest_post.title }}</a></h3>
      <p>{{ latest_post.excerpt | strip_html | truncate: 260 }}</p>
      <a href="{{ latest_post.url | relative_url }}" class="read-more">Read more</a>
    </article>
  </section>
{% endif %}

<section class="recent-posts">
  <div class="section-heading">
    <p class="eyebrow">Archive</p>
    <h2>More posts</h2>
  </div>
  <div class="posts-grid">
    {% for post in site.posts offset:1 limit:4 %}
      <article class="post-card">
        <div class="post-meta">{{ post.date | date: "%B %-d, %Y" }}</div>
        <h3><a href="{{ post.url | relative_url }}">{{ post.title }}</a></h3>
        <p>{{ post.excerpt | strip_html | truncate: 150 }}</p>
        <a href="{{ post.url | relative_url }}" class="read-more">Read more</a>
      </article>
    {% endfor %}
  </div>
  <div class="view-all">
    <a href="{{ '/blog/' | relative_url }}">View all posts</a>
  </div>
</section>

<section class="home-sections" aria-label="Site sections">
  <article class="section-card">
    <p class="eyebrow">Books</p>
    <h2><a href="{{ '/books/' | relative_url }}">Reading notes</a></h2>
    <p>A living shelf of books I’ve read, what stayed with me, and what I’m working through now.</p>
  </article>
  <article class="section-card">
    <p class="eyebrow">Lab</p>
    <h2><a href="{{ '/projects/' | relative_url }}">Experiments</a></h2>
    <p>Older projects, prototypes, and useful bits that do not need to be portfolio-ready to be worth keeping.</p>
  </article>
  <article class="section-card">
    <p class="eyebrow">Identity</p>
    <h2><a href="https://panashe.nz">Panashe.nz</a></h2>
    <p>My profile, CV, selected work, and contact details live on my real-name site.</p>
  </article>
</section>

<section class="home-faq" aria-label="Questions">
  <h2>What is PMN?</h2>
  <p>PMN, short for Panashe's Panache Panacea, is my personal workshop for reading notes, essays, fragments, lab ideas and half-polished things still worth keeping.</p>
  <h2>Who writes it?</h2>
  <p>Panashe. My profile, CV, selected work and contact details live on <a href="https://panashe.nz">panashe.nz</a>.</p>
  <h2>Where can I read the writing?</h2>
  <p>Essays and notes are on the <a href="{{ '/blog/' | relative_url }}">blog</a>, and what I have read is on the <a href="{{ '/books/' | relative_url }}">books</a> page.</p>
</section>
