# json-feed

Use this package when you publish or read a JSON Feed.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/json-feed", branch: "main")`
- `.product(name: "JSON Feed", package: "json-feed")`
- `.product(name: "JSON Feed Foundation Integration", package: "json-feed")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `JSON Feed` (library)
- `JSON Feed Foundation Integration` (library)

## Traits

- `Foundation`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### JSON_Feed

- `JSONFeed` (enum)
- `JSONFeed.Attachment` (struct)
- `JSONFeed.Author` (struct)
- `JSONFeed.Error` (enum)
- `JSONFeed.Feed` (struct)
- `JSONFeed.Hub` (struct)
- `JSONFeed.Item` (struct)
