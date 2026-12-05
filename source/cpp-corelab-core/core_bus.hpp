// +---------------------------------------------------------------------------+
// | CoreLAB v0.1 - Modular Processor Simulation Framework                     |
// | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                      |
// | core_bus.hpp                                                              |
// | System bus interface header for C++                                       |
// +---------------------------------------------------------------------------+
/* This program is free software: you can redistribute it and/or modify it
  under the terms of the European Union Public License 1.2 version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE. */

#pragma once
#include <cstdint>

// Pascal compatible string
struct PasString31 {
  uint8_t Length;
  char Content [31];
};
// Last bus operation record for BusLogger
struct TBusLogRec {
  PasString31 Operation;
  PasString31 Device;
  PasString31 Address;
  PasString31 RelAddress;
  PasString31 Data;
  PasString31 Status;
};
// Type of system bus
enum TBusType:uint8_t {
  btStandard,
  btMCS4
};

/*  TBusTypeHelper = type helper for TBusType
    function ToString: string;
    function FromString(const Value: string): TBusType;
  end; */

/* IStandardBus */
struct IStandardBus {
  // GUID of the original interface: {A5E6D0B3-4A8B-4C6A-8F51-8D37B1C81234}
  // destructor
  virtual ~IStandardBus() = default;
  // memory functions
  virtual uint8_t ReadMemory(uint32_t AAddress) = 0;
  virtual void WriteMemory(uint32_t AAddress, uint8_t AValue) = 0;
  // I/O functions
  virtual uint8_t ReadPort(uint32_t APort) = 0;
  virtual void WritePort(uint32_t APort, uint8_t AValue) = 0;
};
/* IMCS4Bus */
struct IMCS4Bus {
  // GUID of the original interface: {923A5391-77FD-41FB-B935-046D62F45C18}
  // destructor
  virtual ~IMCS4Bus() = default;
  // common addressing
  virtual void SendSRC(uint8_t AAddress) = 0;
  // RAM functions (r/w memory and w I/O)
  virtual uint8_t ReadRAM() = 0;
  virtual void WriteRAM(uint8_t AData) = 0;
  virtual uint8_t ReadRAMStatus(uint8_t AIndex) = 0;
  virtual void WriteRAMStatus(uint8_t AIndex, uint8_t AData) = 0;
  virtual void WriteRAMIOPort(uint8_t AData) = 0;
  // ROM functions (r memory and r/w I/O)
  virtual uint8_t ReadROM(uint16_t AAddress) = 0;
  virtual uint8_t ReadROMIOPort() = 0;
  virtual void WriteROMIOPort(uint8_t AData) = 0;
};

/*
// ---- HELPER FOR OWN TYPES ----
function TBusTypeHelper.ToString: string;
begin
  WriteStr(Result, Self);
end;

function TBusTypeHelper.FromString(const Value: string): TBusType;
begin
  Result := TBusType(GetEnumValue(TypeInfo(TBusType), Value));
end; */
