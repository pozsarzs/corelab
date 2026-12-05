## TCommandEngine from commandengine unit

`TCommandEngine` is the command execution engine. It tokenizes command lines,
resolves command names through a command registry, creates command objects,
executes them in the current running mode, executes associated actions and
stores the resulting exit code.

### Protected fields

|Name            |Type              |Description                                                             |
|----------------|------------------|------------------------------------------------------------------------|
|`FActionList`   |`TActionList`     |Optional action list used by `ExecuteAction`.                           |
|`FExitRequested`|`Boolean`         |Exit state received from the most recently executed command.            |
|`FLastExitCode` |`Integer`         |Exit code returned by the most recently executed command-line operation.|
|`FParser`       |`TCommandParser`  |Command parser created by the constructor.                              |
|`FRegistry`     |`TCommandRegistry`|Command registry used for command lookup.                               |
|`FRunningMode`  |`TCommandScope`   |Current execution mode.                                                 |

### Public methods

|Name                                                   |Flags|Description                                                                             |
|-------------------------------------------------------|:---:|----------------------------------------------------------------------------------------|
|`constructor Create;`                                  |Vi   |Creates the command context and command parser.                                         |
|`destructor Destroy;`                                  |Or   |Frees the command context and parser.                                                   |
|`function ExecuteAction(const AName: string): Boolean;`|Vi   |Searches the assigned action list for an action with the specified name and executes it.|
|`function ExecuteLine(const ALine: string): Integer;`  |Vi   |Processes and executes one command line.                                                |

### Public properties

|Name           |Type              |Access    |Description                               |
|---------------|------------------|----------|------------------------------------------|
|`ExitRequested`|`Boolean`         |read      |Exit state set by the executed command.   |
|`ActionList`   |`TActionList`     |read/write|Action list used for post-command actions.|
|`Registry`     |`TCommandRegistry`|read/write|Registry used to resolve command names.   |
|`LastExitCode` |`Integer`         |read      |Result of the last `ExecuteLine` call.    |
|`RunningMode`  |`TCommandScope`   |read/write|Current command execution mode.           |

### ExecuteLine result codes

|Code |Condition                                                |
|----:|---------------------------------------------------------|
|`0`  |Empty/comment line or successful command execution.      |
|`-1` |Command name is not registered.                          |
|`-2` |The command is not permitted in the current running mode.|
|`-3` |Argument number error.                                   |  
|`-4` |Cannot run under simulation.                             |  
|other|Return value supplied by the command's `Execute` method. |
