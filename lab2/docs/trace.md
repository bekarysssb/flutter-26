# A planted crash, read (R38)

How to produce it (then revert): in `lib/features/countries/country.dart`, change `json.field<num>('population')` to `json['population'] as String` and run with `--dart-define=USE_FAKES=true`. Open Countries.

## The stack trace

```
TODO: paste the first ~10 lines of the red screen / console here
```

## Annotated

| | |
|---|---|
| Message | TODO, e.g. `type 'int' is not a subtype of type 'String' in type cast` |
| First own frame | TODO, e.g. `Country.fromJson (package:trips/features/countries/country.dart:41:37)` (file, line **and column**) |
| Path to it | TODO, e.g. `FakeCountryRepository._all` → `Country.fromJson` → the cast |
| Why the app did not turn it into a BadResponseException | a bare `as` throws TypeError, not FieldError, so the repository's `on FieldError` does not catch it. That is the reason the models use `JsonFields` |
| Fix | back to `json.field<num>('population').toInt()` |
