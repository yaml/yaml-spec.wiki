# DEPRECATED

This wiki page has been deprecated.

See new the new [YAML 1.3 Specification Proposal](../blob/spec-1.3/YAML-1-3-Spec-Proposal.md).

# Overview

This document is a list of proposed changes for YAML 1.3 and YAML 2.0. Both
versions can be specced (and even implemented) at the same time.

The spirit of 1.3 is to remove the unintended and troublesome warts of YAML
1.2, without breaking much if any existing YAML. The spirit of 2.0 is to build
on top of 1.3 and make a YAML that supports the obvious needs of YAML users.

This document replaces the prior YAML RFC's found here:
https://github.com/yaml/yaml-spec/wiki/YAML-RFC-Index
The idea is to put everything in a more wholistic format for initial
discussion. At some point we can republish this as another RFC set. Having
everything in one place allows us to reorder things and allow people to simply
read through it.

All the proposals should have test cases in the YAML test suite backing them
up. At the end of the day, we want YAML to be completely and unambiguously
defined by a test suite as the SSoT. We'll still have traditional grammar and
textual spec info, but every grammar rule and assertion will be back up by test
cases.


# About Schema

YAML was intentionally created as an "incomplete" serialization language. By
this, we mean that any YAML document taken out of context, has an ambiguous
meaning.

To process YAML you need a corpus of extra information that indicates which
values mean what. The term "schema" is a blanket concept that means "all the
extra information needed to process the YAML in the manner implied by the
context".

In the real world, this "schema" is simply the code that was used to create a
given YAML processor. Some of the more sophisticated YAML frameworks support
more than one schema option to use.

In the future, we want to have a textual schema language, that can used like:
```
my-object = yaml.load("file.yaml", "file.schema")
```

YAML does define a default schema that should be used as closely as the
implementation can possibly support.


# About Versioning

YAML has a parser directive to indicate the version of the YAML spec intended
for the document. To make YAML simpler, it is desirable to simply get rid of
that. People rarely if ever use the versioning syntax.

Like we said above, a given YAML document on its own, is incomplete. It needs
context and schema to be processed. Therefore the version of YAML being used is
just a context or schema detail.

The processor being used is going to expect the YAML in a certain version
format. In situations where more than one version is in play, it is up to the
user or the framework to differentiate.

That said, we should make every attempt to not have something that was valid in
1.2, be valid but semantically different in 1.3.


# About Stack

YAML processing should be discussed as a stack of transformations that happen
when taking information from text-to-native (the "load" stack) and
native-to-text (the "dump" stack). Certain dicreet operations can be discussed
to happen at each stack layer.

By defining a typical processing stack, we have the ability to discuss what
may, must or must not occur at each phase.

It is not a requirement that any YAML processor be implemented using this exact
stack (or even a stack at all) but it allows us to talk about YAML processing
in a more specific and granular way.


## Basic Load Stack

This set of transforms takes YAML text as a byte stream of unicode encoded
character (UTF8, UTF16, etc), from a file, socket, string etc and transforms
them towards a form that a computer program can work with. It may take the
inforation all the way into a language native data structure, or it may stop
short, depending on the application.

At each level of the load stack certain details may be discarded (BOMs,
indentation, quoting styles, comments, line numbers, etc) although it is up to
the implementor where those things happen.

* Read - `Byte Stream -> Unicode Character Stream`
* Scan - `Unicode Character Stream -> Substrings`
* Lex - `Substrings -> Tokens`
* Parse - `Tokens -> Events`
* Compose - `Events -> YAML Representation Graph`
* Construct - `YAML Representation Graph -> Native Data Structure`

The Scan and Lex levels are often combined, but it is useful to talk about them
separately.


## Basic Dump Stack

This set of transforms take data from a program's in-memory state and move them
towards a YAML byte stream.

At each level of the dump stack certain details must be
provided/gleaned/guessed (indentation, quoting style, character encoding, etc)
to move the data along. This might be part of a "schema" or it might need to be
provided by the user of the YAML processor.

* Represent - `Native Data Structure -> YAML Representation Graph`
* Serialize - `YAML Representation Graph -> Events`
* Emit - `Events -> Tokens`
* Format - `Tokens -> Substrings`
* Join - `Substrings -> Unicode Character Stream`
* Write - `Unicode Character Stream -> Byte Stream`

The Emit Format and Join levels are often combined.



# YAML 1.3

The basic idea behind 1.3 is to make YAML simpler. YAML 1.2 is quite complex.
Defining it happens at multiple layers (not just a grammar). The current
grammar has ambiguities and unintended consequences.

There are a lot of edge cases in the 1.2 spec that:
* Were not intended by the authors
* People don't use or use often
* Make parsing really hard to do sanely

In 1.3 we want to make changes that:
* Disallow things that we didn't intend
* Disallow things that are barely know and add little value
* Make writing parsers much simpler



# YAML 1.3 Proposed Additions

We don't want to add much to the language at all in 1.3. Still there are a few
possibilities worth considering. These additions would be errors in YAML 1.2.

## Allow Hard Tabs for Indentation

The number one complaint about YAML is its lack of tabs for indentation. The
creators spent a solid 3 months discussing how to allow them, before deciding
that disallowing them was the best decision.

This proposal is all-or-nothing. ie Only spaces or only tabs. Furthermore, one
tab indicates one level of indentation (unlike spaces where you can have any
number at any level). It is an error if spaces are found where indentation is
expected after tabs have been used, and vice versa. It is also an error if more
than one tab is used to increase an indentation level.

One of the possible drawbacks is that YAML documents with different indentation
choices cannot be blindly concatenated with `---` lines between them. This is a
dubious use case at best.

On the other hand we could make it so that indentation style was per document
rather than per stream.

## Allow `:` on same line as `?`

If the key node following a `?` is one line, the `:` and value can be on the
same line.

Otherwise, the `:` must be in the same column as the `?`.



# YAML 1.3 Proposed Removals

## Remove the 1024 character lookahead limit

There is a lookahead problem where a given node might be a single value or it
might be a mapping key.

<details>
<summary>RFC-001</summary>
<blockquote>
# RFC-1 -- Remove the 1024 character limit

## Status

2017/05/06 - **Approved (1.3)** - @flyx @ingydotnet @perlpunk #YS17

## Problem

Within block structures there is currently a 1024 character limit to see
whether a node is a key for a new mapping or not. With a few changes this
restriction can be removed.

## Proposal

When the explicit key indicator '?' is not used, content must be scanned to see
whether it is being used as a map key or not. Keys may by plain or quoted
scalars, or flow collections. YAML 1.2 has a 1024 character scan limit. This is
an ugly limitation and can hopefully be removed.

Implicit block mapping keys will have to be one line scalars. Anything else
requires them to be explicitly marked by the `? ` indicator. The primary change
is to no lonager allow implicit flow collections as keys. See [[RFC-7]].

## Examples

## Discussion

@ingydotnet - Does the 1024 limit also exist for nodes inside flow structures?

## Tests

## See Also

* [[RFC-7]]

</blockquote>
</details>


## Disallow implicit mappings inside flow sequences

This causes a complicated lookahead situation.

This is not allowed: `[ foo: bar ]`

Needs to be: `[ {foo: bar} ]`

## Disallow flow collections as implicit block mapping keys

This causes a complicated lookahead situation.

```
i# Not allowed:
[1, 2]: 3
# Allowed:
? [1, 2]: 3
```

## Remove `?` indicator from flow collections

The bracket syntax for mappings is clear enough that we don't need the `?` key
indicator in flow constructs. We only need it for block keys.

## Disallow untagged empty string node value

Having "nothing" mean "something" causes a lot of parser ambiguities.

We could require that `!null` always be used for null values.

We should make a list of places where "nothing" is ambiguous and where it is
not. Also find uses of this in the wild.

## Anchors come before tags

Currently we allow a node to have its anchor and tag in any order. It may be
simpler to specify and implement that they only are allowed in a particular
order.

## Anchors and tags on same line and after parent line

Allowed:
```
--- &anchor !tag
content

key: &anchor !tag
  content

- @anchor !tag content
...
```

## Disallow hard tabs as syntax separation space

Currently we allow a tab after a k/v separating colon `:\t`.

## Disallow hard tabs in content of folded scalars

The only place where hard tabs should be allowed as content is in literal
scalars.

## Limit character set used for alias names

Anchor names should be one or more "words" using the characters
`A-Z | a-z | 0-9` separated from each other by a single character from the set
`'-' | '_' | '.' | '/'`.

## Maximum 10 spaces for indentation

YAML allows any given number greater than 0 of spaces for indentation. There is
really no reason to allow more than 10 spaces per indentation level.

## Don't support carriage return `\r` as a break character

No modern systems use a carriage return as a line ending any more. We only
support `\r\n` and `\n`.

## Multiline Block Scalars must be visually indented

Not allowed:
```
--- |
foo
bar
```

## Remove wiki-like syntax from folded block scalars





# YAML 1.3 Proposed Changes

These proposals are neither additions are retractions.

## Change How we Think of Indentation

YAML has always considered every block node (including the top level node) to
be indented. For various implemntation reasons the top level indentation level
is considered to be -1.

This leads to confusion when discussing indentation.

A better way to think of this is that all top level block nodes are unindented,
and all children nodes are indented. The indentation level is the number of
spaces before the content (minus the indentation level of any indented parent
nodes).

Also we make it illegal to have the top level node be indented at all. It
always starts in the first column.

## The `- ` in front of a sequence entry is considered indentation

It may make it simpler to consider the sequence element marker (dash + ws) to
be a distinct part of the indentation.

This possibly conflicts with other proposals. Needs more thought...

## Rules concerning `---` document separators

* Top level scalar nodes require `---`
* Top level node with anchor or tag requires `---`
* If a flow node starts on `---` line, it must all be on `---` line.
* A top level tag / anchor must be on same line as `---`

## Keys containing non-word characters require quotes

In the real world, mapping keys almost never have spaces (or many other chars)
in them. If we require that they be quoted, we can relax other things (like
allowing `: ` in block scalar values).

## Default schema changes

* true, false and null should be dumped as `!true`, `!false`, and `!null` by default
* Only numeric, 'true', 'false' and 'null' plain scalar values load as non-string by default
* The 'true', 'false' and 'null' plain scalar values becoming strings should be deprecated

## Deprecate directives

When we have a proper schema language the `%YAML` and `%TAG` directives won't
be needed. We should deprecate them in 1.3 and eliminate them in 2.0.

This also frees up the `%` character for other things.

## Don't consider `%` as a special character

`%` only has syntax meaning in very specific contexts. If we require quoting keys
