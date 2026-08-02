# CelebrityTracker (iOS)

This is my first proper iOS app. It lets you follow celebrities and get a news feed about them, pulled from a backend API I built myself.

Backend repo (AdonisJS): https://github.com/Seb-Hsu/celebrity-tracker-api

screenshots:

<img src="Screenshots/feed.png" width="200" />
<img src="Screenshots/following.png" width="200" />
<img src="Screenshots/add-celebrity.png" width="200" />
<img src="Screenshots/summary.png" width="200" />

## What it does

- Add celebrities to follow (just a name, plus an optional native-language name for better search results)
- Feed tab shows news about the people you follow, sorted by date
- Filter feed by celebrity
- Pull to refresh
- Tap an article to read the summary and open the full article
- App UI works in English, Simplified Chinese, and Traditional Chinese

## Why NewsAPI and not actual social media posts

Originally I wanted this to pull real Instagram/Facebook posts, but Meta doesn't let third-party apps read arbitrary public accounts' content without the account owner authorizing your specific app. So the app pulls entertainment news instead. Different from what I first pictured, but it's real, legal, working data instead of something built on a workaround.

## How it's built

SwiftUI, MVVM-ish structure:

```
CelebrityTracker/
├── Models/       # Celebrity, FeedPost, FeedResponse
├── Stores/       # CelebrityStore - persistence + following logic
├── Services/     # FeedService - the actual networking
├── Views/
│   ├── Feed/
│   ├── Following/
│   └── Settings/
```

Networking is URLSession + async/await, decoding JSON with Codable. Following list is saved locally with UserDefaults. Localization is done through Xcode's String Catalog.

## Bugs I actually had to fix (not just happy-path stuff)

- **NewsAPI and Chinese names**: searching a Taiwanese celebrity's name in Simplified Chinese returned basically nothing relevant - had to switch to Traditional Chinese since that's what their actual press coverage uses.
- **A band literally called "Energy"**: searching just "Energy" returned power industry news, obviously. Fixed by letting the search term be different from the display name (e.g. "Energy 男團" for search, "Energy" shown in the app).
- **Pull-to-refresh kept cancelling itself**: turned out I was swapping the whole List view out for a loading spinner during refresh, which killed the in-flight refresh task since the List (and its attached task) got removed from the view hierarchy. Fixed by only showing the full spinner on the very first load, not on refreshes.
- **Feed wasn't sorted**: when following more than one celebrity, the feed showed all of person A's articles then all of person B's, instead of mixed by date. Backend wasn't sorting the merged results - fixed with a simple sort by publishedAt before returning the response.

## Backend

API is AdonisJS + TypeScript, deployed free on Render. It calls NewsAPI per followed celebrity, merges and caches results (15 min per-celebrity cache so I don't burn through NewsAPI's free rate limit), and handles missing/null fields gracefully since NewsAPI doesn't always return complete data. More detail in that repo's README.

## Running it

1. Open `CelebrityTracker.xcodeproj` in Xcode
2. Point `baseURL` in `Services/FeedService.swift` at the backend (local or the deployed Render URL)
3. Run it

---

Built this to actually learn iOS by building something real instead of doing isolated tutorials. First time doing full-stack on my own - front end and backend both, including deploying the backend myself.
