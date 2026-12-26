{ +--------------------------------------------------------------------------+ }
{ | CoreLab v0.1 - Modular Processor Simulation Framework                    | }
{ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                     | }
{ | simulationthread.pas                                                     | }
{ | Thread for simulation                                                    | }
{ +--------------------------------------------------------------------------+ }
{ This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. }

unit simulationthread;
interface
{$MODE OBJFPC}{$H+}
uses
  Classes, {$IFDEF UNIX} CThreads, {$ENDIF} SyncObjs, core_cpu, ucommon;
type
  // simulation state type
  TSimulationMode = (smNone, smCPURun, smCPUStep, smCPUStop);
  { TSimulationThread }
  TSimulationThread = class(TThread)
  private
    FCPU:        TCPU;                                              // processor
    FDelay:      Integer;                         // Running delay between steps
    FEvent:      PRTLEvent;                                 // event for wake up
    FMode:       TSimulationMode;                            // simulation state
    FPendingNMI: Boolean;                                 // pending NMI request
    FStateLock:  TCriticalSection;                 // lock for thread state vars
    function GetDelay: Integer;
    function GetMode: TSimulationMode;
    procedure SetCPU(ACPU: TCPU);
    procedure SetDelay(ADelay: Integer);
  protected
    procedure Execute; override;
  public
    constructor Create;
    destructor Destroy; override;
    procedure CPURun;
    procedure CPUStep;
    procedure CPUStop;
    procedure CPUNMI;
    property CPU: TCPU write SetCPU;
    property Mode: TSimulationMode read GetMode;
    property Delay: Integer read GetDelay write SetDelay;
  end;

implementation

{ TSimulationThread }

// CREATE INSTANCE
constructor TSimulationThread.Create;
begin
  inherited Create(True);
  FCPU := nil;
  FDelay := 1000;
  FEvent := RTLEventCreate;
  FMode := smNone;
  FPendingNMI := False;
  FStateLock := TCriticalSection.Create;
end;

// DESTROY INSTANCE
destructor TSimulationThread.Destroy;
begin
  FStateLock.Acquire;
  try
    FMode := smNone;
    FPendingNMI := False;
  finally
    FStateLock.Release;
  end;
  Terminate;
  RTLEventSetEvent(FEvent);
  if Suspended then Start;
  WaitFor;
  RTLEventDestroy(FEvent);
  FStateLock.Free;
  inherited Destroy;
end;

// GET DELAY
function TSimulationThread.GetDelay: Integer;
begin
  FStateLock.Acquire;
  try
    Result := FDelay;
  finally
    FStateLock.Release;
  end;
end;

// GET MODE
function TSimulationThread.GetMode: TSimulationMode;
begin
  FStateLock.Acquire;
  try
    Result := FMode;
  finally
    FStateLock.Release;
  end;
end;

// SET CPU
procedure TSimulationThread.SetCPU(ACPU: TCPU);
begin
  GlobalSimLock.Acquire;
  try
    FCPU := ACPU;
  finally
    GlobalSimLock.Release;
  end;
end;

// SET DELAY
procedure TSimulationThread.SetDelay(ADelay: Integer);
begin
  if ADelay < 0 then ADelay := 0;
  FStateLock.Acquire;
  try
    FDelay := ADelay;
  finally
    FStateLock.Release;
  end;
end;

// RUN SIMULATION
procedure TSimulationThread.CPURun;
begin
  FStateLock.Acquire;
  try
    FMode := smCPURun;
  finally
    FStateLock.Release;
  end;
  RTLEventSetEvent(FEvent);
end;

// STEP SIMULATION
procedure TSimulationThread.CPUStep;
begin
  FStateLock.Acquire;
  try
    FMode := smCPUStep;
  finally
    FStateLock.Release;
  end;
  RTLEventSetEvent(FEvent);
end;

// REQUEST STOP SIMULATION
procedure TSimulationThread.CPUStop;
begin
  FStateLock.Acquire;
  try
    FMode := smCPUStop;
  finally
    FStateLock.Release;
  end;
  RTLEventSetEvent(FEvent);
end;

// REQUEST NMI
procedure TSimulationThread.CPUNMI;
begin
  FStateLock.Acquire;
  try
    FPendingNMI := True;
  finally
    FStateLock.Release;
  end;
  RTLEventSetEvent(FEvent);
end;

// EXECUTE THREAD
procedure TSimulationThread.Execute;
var
  CurrentMode: TSimulationMode;
  DelayVal:    Integer;
  DoNMI:       Boolean;
  NeedWait:    Boolean;
begin
  while not Terminated do
  begin
    // read current state safely
    FStateLock.Acquire;
    try
      DoNMI := FPendingNMI;
      FPendingNMI := False;
      CurrentMode := FMode;
      DelayVal := FDelay;
    finally
      FStateLock.Release;
    end;

    // handle pending NMI (works in both idle and running state)
    if DoNMI then
    begin
      GlobalSimLock.Acquire;
      try
        if Assigned(FCPU) then FCPU.NMI;
      finally
        GlobalSimLock.Release;
      end;
      if Terminated then Break;
    end;

    // handle simulation mode
    case CurrentMode of
      smNone:
        begin
          // wait for next command if nothing new arrived meanwhile
          FStateLock.Acquire;
          try
            NeedWait := (FMode = smNone) and (not FPendingNMI);
          finally
            FStateLock.Release;
          end;
          if NeedWait and (not Terminated) then
            RTLEventWaitFor(FEvent);
        end;

      smCPURun:
        begin
          GlobalSimLock.Acquire;
          try
            if Assigned(FCPU) then FCPU.Step;
          finally
            GlobalSimLock.Release;
          end;
          // interruptible delay between steps
          if (DelayVal > 0) and (not Terminated) then
          begin
            FStateLock.Acquire;
            try
              NeedWait := (FMode = smCPURun) and (not FPendingNMI);
            finally
              FStateLock.Release;
            end;
            if NeedWait then
              RTLEventWaitFor(FEvent, DelayVal);
          end;
        end;

      smCPUStep:
        begin
          GlobalSimLock.Acquire;
          try
            if Assigned(FCPU) then FCPU.Step;
          finally
            GlobalSimLock.Release;
          end;
          FStateLock.Acquire;
          try
            if FMode = smCPUStep then FMode := smNone;
          finally
            FStateLock.Release;
          end;
        end;

      smCPUStop:
        begin
          GlobalSimLock.Acquire;
          try
            if Assigned(FCPU) then FCPU.Stop;
          finally
            GlobalSimLock.Release;
          end;
          FStateLock.Acquire;
          try
            if FMode = smCPUStop then FMode := smNone;
          finally
            FStateLock.Release;
          end;
        end;
    end;
  end;
end;

end.
