## TToken from token unit

`TToken` represents one lexical token produced by `TCommandParser`. It stores
the original token text without further interpretation.

### Protected fields

|Name      |Type    |Description                      |
|----------|--------|---------------------------------|
|`FRawText`|`string`|Raw textual content of the token.|

### Public methods

|Name                                         |Flags|Description                                      |
|---------------------------------------------|:---:|-------------------------------------------------|
|`constructor Create(const ARawText: string);`|Ri,Vi|Creates a token and stores the supplied raw text.|
|`destructor Destroy;`                        |Or   |Destroys the token object.                       |

### Public properties

|Name     |Type    |Access|Description              |
|---------|--------|------|-------------------------|
|`RawText`|`string`|read  |Text stored in the token.|
