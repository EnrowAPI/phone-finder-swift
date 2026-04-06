# Phone Finder - Swift Library

[![Swift 5.9+](https://img.shields.io/badge/Swift-5.9+-orange.svg)](https://swift.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![GitHub stars](https://img.shields.io/github/stars/EnrowAPI/phone-finder-swift)](https://github.com/EnrowAPI/phone-finder-swift)
[![Last commit](https://img.shields.io/github/last-commit/EnrowAPI/phone-finder-swift)](https://github.com/EnrowAPI/phone-finder-swift/commits)

Find mobile phone numbers from LinkedIn profiles or a name and company. Integrate phone discovery into your iOS or macOS app, sales outreach, or enrichment pipeline.

Powered by [Enrow](https://enrow.io) -- only charged when a phone number is found.

## Installation

Add the package with Swift Package Manager:

```swift
dependencies: [
    .package(url: "https://github.com/EnrowAPI/phone-finder-swift", from: "1.0.0"),
]
```

Requires Swift 5.9+. Zero dependencies -- uses only Foundation `URLSession`.

## Simple Usage

### Search by LinkedIn URL (preferred)

```swift
import PhoneFinder

let search = try await PhoneFinder.find(
    apiKey: "your_api_key",
    linkedinUrl: "https://www.linkedin.com/in/timcook/"
)

let result = try await PhoneFinder.getResult(apiKey: "your_api_key", id: search.id)

print(result.number)        // +14155551234
print(result.country)       // US
print(result.qualification) // found
```

### Search by name and company

```swift
let search = try await PhoneFinder.find(
    apiKey: "your_api_key",
    fullName: "Tim Cook",
    companyDomain: "apple.com"
)
```

`find` returns a search ID. The search runs asynchronously on the server -- call `getResult` to retrieve the result once it is ready. You can also pass a `webhook` URL to get notified automatically.

## Search by company name

If you don't have the domain, you can search by company name instead.

```swift
let search = try await PhoneFinder.find(
    apiKey: "your_api_key",
    fullName: "Tim Cook",
    companyName: "Apple Inc."
)
```

## Bulk search

```swift
let batch = try await PhoneFinder.findBulk(
    apiKey: "your_api_key",
    searches: [
        BulkSearch(linkedinUrl: "https://www.linkedin.com/in/timcook/"),
        BulkSearch(fullName: "Satya Nadella", companyDomain: "microsoft.com"),
        BulkSearch(fullName: "Jensen Huang", companyName: "NVIDIA"),
    ]
)

// batch.batchId, batch.total, batch.status

let results = try await PhoneFinder.getBulkResults(apiKey: "your_api_key", id: batch.batchId)
// results.results -- array of PhoneResult
```

Up to 5,000 searches per batch. Pass a `webhook` URL to get notified when the batch completes.

## Error handling

```swift
do {
    let _ = try await PhoneFinder.find(
        apiKey: "bad_key",
        linkedinUrl: "https://www.linkedin.com/in/test/"
    )
} catch let error as PhoneFinderError {
    print(error.statusCode) // HTTP status code
    print(error.message)    // API error description
    // Common errors:
    // - "Invalid or missing API key" (401)
    // - "Your credit balance is insufficient." (402)
    // - "Rate limit exceeded" (429)
}
```

## Getting an API key

Register at [app.enrow.io](https://app.enrow.io) to get your API key. You get **50 free credits** with no credit card required.

50 credits per phone found (only charged when found). Paid plans start at **$17/mo** for 20 phones up to **$497/mo** for 2,000 phones. See [pricing](https://enrow.io/pricing).

## Documentation

- [Enrow API documentation](https://docs.enrow.io)
- [Full Enrow SDK](https://github.com/EnrowAPI/enrow-swift) -- includes email finder, email verifier, reverse email lookup, and more

## License

MIT -- see [LICENSE](LICENSE) for details.
