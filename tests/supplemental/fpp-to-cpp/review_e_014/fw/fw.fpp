module Fpp {

  module ToCpp {

    enum Phases {
      configConstants
      configObjects
      instances
      initComponents
      configComponents
      regCommands
      readParameters
      loadParameters
      startTasks
      stopTasks
      freeThreads
      tearDownComponents
      deinitComponents
    }

  }

}

module Fw {

  @ The buffer type
  type Buffer

  @ Port for sending a buffer
  port BufferSend(
                   @ The buffer
                   ref fwBuffer: Fw.Buffer
                 )

  @ Port for getting a buffer
  @ Returns the buffer
  port BufferGet(
                  @ The requested size
                  $size: FwSizeType
                ) -> Fw.Buffer

}

module Fw {

  type CmdArgBuffer

  @ Command registration port
  port CmdReg(
               opCode: FwOpcodeType @< Command Op Code
             )

  @ Port for sending commands
  port Cmd(
            opCode: FwOpcodeType @< Command Op Code
            cmdSeq: U32 @< Command Sequence
            ref args: CmdArgBuffer @< Buffer containing arguments
          )

  @ Enum representing a command response
  enum CmdResponse {
    OK = 0 @< Command successfully executed
    INVALID_OPCODE = 1 @< Invalid opcode dispatched
    VALIDATION_ERROR = 2 @< Command failed validation
    FORMAT_ERROR = 3 @< Command failed to deserialize
    EXECUTION_ERROR = 4 @< Command had execution error
    BUSY = 5 @< Component busy
  }

  @ Port for sending command responses
  port CmdResponse(
                    opCode: FwOpcodeType @< Command Op Code
                    cmdSeq: U32 @< Command Sequence
                    response: CmdResponse @< The command response argument
                  )

}

module Fw {

  # ----------------------------------------------------------------------
  # Types
  # ----------------------------------------------------------------------

  enum DpState: U8 {
    @ The untransmitted state
    UNTRANSMITTED
    @ The partially transmitted state
    @ A data product is in this state from the start of transmission
    @ until transmission is complete.
    PARTIAL
    @ The transmitted state
    TRANSMITTED
  } default UNTRANSMITTED

  # ----------------------------------------------------------------------
  # Ports
  # ----------------------------------------------------------------------

  @ Port for synchronously getting a data product buffer
  @ Returns the status
  @
  @ On return, buffer should be set to a valid buffer large enough
  @ to hold a data product packet with the requested data size (if
  @ status is SUCCESS) or an invalid buffer (if status is FAILURE).
  port DpGet(
      @ The container ID (input)
      $id: FwDpIdType
      @ The data size of the requested buffer (input)
      dataSize: FwSizeType
      @ The buffer (output)
      ref buffer: Fw.Buffer
  ) -> Fw.Success

  @ Port for sending a request for a data product buffer to
  @ back a data product container. The request is for a buffer
  @ large enough to hold a data product packet with the requested
  @ data size.
  port DpRequest(
      @ The container ID
      $id: FwDpIdType
      @ The data size of the requested buffer
      dataSize: FwSizeType
  )

  @ Port for receiving a response to a buffer request
  port DpResponse(
      @ The container ID
      $id: FwDpIdType
      @ The buffer
      buffer: Fw.Buffer
      @ The status
      status: Fw.Success
  )

  @ Port for sending a data product buffer
  port DpSend(
      @ The container ID
      $id: FwDpIdType
      @ The buffer
      buffer: Fw.Buffer
  )

}

module Fw {

  type LogBuffer
  type TextLogString

  @ Enum representing event severity
  enum LogSeverity {
    FATAL = 1 @< A fatal non-recoverable event
    WARNING_HI = 2 @< A serious but recoverable event
    WARNING_LO = 3 @< A less serious but recoverable event
    COMMAND = 4 @< An activity related to commanding
    ACTIVITY_HI = 5 @< Important informational events
    ACTIVITY_LO = 6 @< Less important informational events
    DIAGNOSTIC = 7 @< Software diagnostic events
  }

  @ Event log port
  port Log(
            $id: FwEventIdType @< Log ID
            ref timeTag: Fw.Time @< Time Tag
            $severity: LogSeverity @< The severity argument
            ref args: LogBuffer @< Buffer containing serialized log entry
          )


  @ Text event log port
  @ Use for development and debugging, turn off for flight
  port LogText(
                $id: FwEventIdType @< Log ID
                ref timeTag: Fw.Time @< Time Tag
                $severity: LogSeverity @< The severity argument
                ref $text: Fw.TextLogString @< Text of log message
              )

}

module Fw {

  type ParamBuffer

  @ Enum representing parameter validity
  enum ParamValid {
    UNINIT = 0
    VALID = 1
    INVALID = 2
    DEFAULT = 3
  }

  @ Port for getting a parameter
  port PrmGet(
               $id: FwPrmIdType @< Parameter ID
               ref val: ParamBuffer @< Buffer containing serialized parameter value
             ) -> ParamValid

  @ Port for setting a parameter
  port PrmSet(
               $id: FwPrmIdType @< Parameter ID
               ref val: ParamBuffer @< Buffer containing serialized parameter value
             )

}

module Fw {
  
  @ Data structure for Time 
  dictionary struct TimeValue {
    timeBase: TimeBase  @< basis of time (defined by system)
    timeContext: FwTimeContextStoreType  @< user settable value. Could be reboot count, node, etc
    seconds: U32  @< seconds portion of Time
    useconds: U32  @< microseconds portion of Time
  }

  type Time

  @ Time port
  port Time(
    ref $time: Fw.Time @< Reference to Time object
  )

  @ Data structure for Time Interval
  dictionary struct TimeIntervalValue {
    seconds: U32  @< seconds portion of TimeInterval
    useconds: U32  @< microseconds portion of TimeInterval
  }

  type TimeInterval

  @ Time interval port
  port TimeInterval(
    ref timeInterval: Fw.TimeInterval @< Reference to TimeInterval object
  )

  dictionary enum TimeComparison {
    LT = -1
    EQ = 0
    GT = 1
    INCOMPARABLE = 2
  }

}

module Fw {

  type TlmBuffer

  @ Port for sending telemetry
  port Tlm(
            $id: FwChanIdType @< Telemetry Channel ID
            ref timeTag: Fw.Time @< Time Tag
            ref val: TlmBuffer @< Buffer containing serialized telemetry value
          )

  @ Port for getting telemetry
  port TlmGet(
               $id: FwChanIdType @< Telemetry Channel ID
               ref timeTag: Fw.Time @< Time Tag
               ref val: Fw.TlmBuffer @< Buffer containing serialized telemetry value
             )

}

module Fw {

  @ A string stored in a fixed-size buffer
  type String

  @ A value of polymorphic type
  type PolyType

  @ Serialization status
  enum SerialStatus {
    OK, @< Serialization operation succeeded
    FORMAT_ERROR @< Data was the wrong format (e.g. wrong packet type)
    NO_ROOM_LEFT  @< No room left in the buffer to serialize data
  }

  @ Deserialization status
  enum DeserialStatus {
    OK = 0
    BUFFER_EMPTY = 3 @< Deserialization buffer was empty when trying to read data
    FORMAT_ERROR = 4  @< Deserialization data had incorrect values (unexpected data types)
    SIZE_MISMATCH = 5 @< Data was left in in the buffer, but not enough to deserialize
    TYPE_MISMATCH = 6 @< Deserialized type ID didn't match
  }

  @ Enabled and disabled states
  enum Enabled {
    DISABLED @< Disabled state
    ENABLED @< Enabled state
  }

  @ On and off states
  enum On {
    OFF @< Off state
    ON @< On state
  }

  @ Logic states
  enum Logic {
    LOW @< Logic low state
    HIGH @< Logic high state
  }

  @ Open and closed states
  enum Open {
    CLOSED @< Closed state
    OPEN @< Open state
  }

  @ Direction states
  enum Direction {
    IN @< In direction
    OUT @< Out direction
    INOUT @< In/Out direction
  }

  @ Active and inactive states
  enum Active {
    INACTIVE @< Inactive state
    ACTIVE @< Active state
  }

  @ Health states
  enum Health {
    HEALTHY @< Healthy state
    SICK @< Sick state
    FAILED @< Failed state
  }

  @ Success/Failure
  enum Success {
      FAILURE @< Representing failure
      SUCCESS @< Representing success
  }

  @ Wait or don't wait for something
  enum Wait {
    WAIT,
    NO_WAIT
  }
}

#####
# PlatformTypes.fpp:
#
# Define platform type alias within this file. To maintain C-compatibility
# leave definitions in global scope.
####

@ The unsigned type of larger sizes internal to the software,
@ e.g., memory buffer sizes, file sizes. Must be unsigned.
@ Supplied by platform, overridable by project.
type PlatformSizeType = U64

@ The signed type of larger sizes internal to the software, used
@ for signed offsets, e.g., file seek offsets. Must be signed.
type PlatformSignedSizeType = I64

@ The type of smaller indices internal to the software, used
@ for array indices, e.g., port indices. Must be signed.
type PlatformIndexType = I16

@ The type of arguments to assert functions. Supplied by platform,
@ overridable by project.
type PlatformAssertArgType = I32

@ The type of task priorities used. Supplied by platform,
@ overridable by project.
type PlatformTaskPriorityType = U8

@ The type of task identifiers. Supplied by platform,
@ overridable by project.
type PlatformTaskIdType = I32

@ The type of queue priorities used. Supplied by platform,
@ overridable by project.
type PlatformQueuePriorityType = U8

# ======================================================================
# AcConstants.fpp
# F Prime configuration constants
# ======================================================================

@ Number of rate group member output ports for ActiveRateGroup
constant ActiveRateGroupOutputPorts = 10

@ Number of rate group member output ports for PassiveRateGroup
constant PassiveRateGroupOutputPorts = 10

@ Used to drive rate groups
constant RateGroupDriverRateGroupPorts = 3

@ Used for command and registration ports
constant CmdDispatcherComponentCommandPorts = 30

@ Used for uplink/sequencer buffer/response ports
constant CmdDispatcherSequencePorts = 5

@ Used for dispatching sequences to command sequencers
constant SeqDispatcherSequencerPorts = 2

@ Used for sizing the command splitter input arrays
constant CmdSplitterPorts = CmdDispatcherSequencePorts

@ Number of static memory allocations
constant StaticMemoryAllocations = 4

@ Used to ping active components
constant HealthPingPorts = 25

@ Used for broadcasting completed file downlinks
constant FileDownCompletePorts = 1

@ Used for number of Fw::Com type ports supported by Svc::ComQueue
constant ComQueueComPorts = 2

@ Used for number of Fw::Buffer type ports supported by Svc::ComQueue
constant ComQueueBufferPorts = 1

@ Used for maximum number of connected buffer repeater consumers
constant BufferRepeaterOutputPorts = 10

@ Size of port array for DpManager
constant DpManagerNumPorts = 5

@ Size of processing port array for DpWriter
constant DpWriterNumProcPorts = 5

@ The size of a file name string
constant FileNameStringSize = 200

@ The size of an assert text string
constant FwAssertTextSize = 256

@ The size of a file name in an AssertFatalAdapter event
@ Note: File names in assertion failures are also truncated by
@ the constants FW_ASSERT_TEXT_SIZE and FW_LOG_STRING_MAX_SIZE, set
@ in FpConfig.h.
constant AssertFatalAdapterEventFileSize = FileNameStringSize

# ----------------------------------------------------------------------
# Hub connections. Connections on all deployments should mirror these settings.
# ----------------------------------------------------------------------

constant GenericHubInputPorts = 10
constant GenericHubOutputPorts = 10
constant GenericHubInputBuffers = 10
constant GenericHubOutputBuffers = 10

# ======================================================================
# FPP file for configuration of the communications stack
# ======================================================================

@ The width of packet descriptors when they are serialized by the framework
dictionary type FwPacketDescriptorType = U16
constant SIZE_OF_FwPacketDescriptorType = 2  @< Size of FwPacketDescriptorType in bytes

module ComCfg {

    @ Spacecraft ID (10 bits) for CCSDS Data Link layer
    dictionary constant SpacecraftId = 0x0044
    
    @ Fixed size of CCSDS TM frames
    dictionary constant TmFrameFixedSize = 1024  # Needs to be at least COM_BUFFER_MAX_SIZE + (2 * SpacePacketHeaderSize) + 1

    @ Aggregation buffer for ComAggregator component
    constant AggregationSize = TmFrameFixedSize - 6 - 6 - 1 - 2  # 2 header (6) + 1 idle byte + 2 trailer bytes

    @ APIDs are 11 bits in the Space Packet protocol, so we use U16. Max value 7FF
    dictionary enum Apid : FwPacketDescriptorType {
        # APIDs prefixed with FW are reserved for F Prime and need to be present
        # in the enumeration. Their values can be changed
        FW_PACKET_COMMAND        = 0x0000  @< Command packet type - incoming
        FW_PACKET_TELEM          = 0x0001  @< Telemetry packet type - outgoing
        FW_PACKET_LOG            = 0x0002  @< Log type - outgoing
        FW_PACKET_FILE           = 0x0003  @< File type - incoming and outgoing
        FW_PACKET_PACKETIZED_TLM = 0x0004  @< Packetized telemetry packet type
        FW_PACKET_DP             = 0x0005  @< Data Product packet type
        FW_PACKET_IDLE           = 0x0006  @< F Prime idle
        FW_PACKET_HAND           = 0x00FE  @< F Prime handshake
        FW_PACKET_UNKNOWN        = 0x00FF  @< F Prime unknown packet
        SPP_IDLE_PACKET          = 0x07FF  @< Per Space Packet Standard, all 1s (11bits) is reserved for Idle Packets
        INVALID_UNINITIALIZED    = 0x0800  @< Anything equal or higher value is invalid and should not be used
    } default INVALID_UNINITIALIZED

    @ Type used to pass context info between components during framing/deframing
    struct FrameContext {
        comQueueIndex: FwIndexType  @< Queue Index used by the ComQueue, other components shall not modify
        apid: Apid                  @< 11 bits APID in CCSDS
        sequenceCount: U16          @< 14 bit Sequence count - sequence count is incremented per APID
        vcId: U8                    @< 6 bit Virtual Channel ID - used for TC and TM
    } default {
        comQueueIndex = 0
        apid = Apid.FW_PACKET_UNKNOWN
        sequenceCount = 0
        vcId = 1
    }

}

# ======================================================================
# FPP file for data products configuration
# ======================================================================

module Fw {

  module DpCfg {

    @ The size in bytes of the user-configurable data in the container
    @ packet header
    constant CONTAINER_USER_DATA_SIZE = 32;

    @ A bit mask for selecting the type of processing to perform on
    @ a container before writing it to disk.
    enum ProcType: U8 {
      @ Processing type 0
      PROC_TYPE_ZERO = 0x01
      @ Processing type 1
      PROC_TYPE_ONE = 0x02
      @ Processing type 2
      PROC_TYPE_TWO = 0x04
    }

  }

}

# ======================================================================
# \title  config/FpConfig.fpp
# \author mstarch
# \brief  FPP alias configuration file
#
# \copyright
# Copyright 2025, by the California Institute of Technology.
# ALL RIGHTS RESERVED.  United States Government Sponsorship
# acknowledged.
#
# FPrime uses FPP to define a set of type aliases for various named types
# used throughout the system. This file is used to configure those types.
# ======================================================================

####
# Integer type aliases:
# Used for the project to override types supplied by the platform for things like sizes, indices, etc.
####

@ The unsigned type of larger sizes internal to the software,
@ e.g., memory buffer sizes, file sizes. Must be unsigned.
type FwSizeType = PlatformSizeType

@ The signed type of larger sizes internal to the software, used
@ for signed offsets, e.g., file seek offsets. Must be signed.
type FwSignedSizeType = PlatformSignedSizeType

@ The type of smaller indices internal to the software, used
@ for array indices, e.g., port indices. Must be signed.
type FwIndexType = PlatformIndexType

@ The type of arguments to assert functions.
type FwAssertArgType = PlatformAssertArgType

@ The type of task priorities used.
type FwTaskPriorityType = PlatformTaskPriorityType

@ The type of queue priorities used.
type FwQueuePriorityType = PlatformQueuePriorityType

@ The id type.
type FwIdType = U32
constant SIZE_OF_FwIdType = 4  @< Size of FwIdType in bytes

@ The type of task priorities used.
type FwTaskIdType = PlatformTaskIdType

####
# GDS type aliases:
# Used for the project to override types shared with GDSes and other remote systems.
####

@ The type of a telemetry channel identifier
dictionary type FwChanIdType = FwIdType
constant SIZE_OF_FwChanIdType = SIZE_OF_FwIdType  @< Size of FwChanIdType in bytes

@ The type of a data product identifier
type FwDpIdType = FwIdType

@ The type of a data product priority
type FwDpPriorityType = U32

@ The type of an event identifier
dictionary type FwEventIdType = FwIdType
constant SIZE_OF_FwEventIdType = SIZE_OF_FwIdType  @< Size of FwEventIdType in bytes

@ The type of a command opcode
dictionary type FwOpcodeType = FwIdType
constant SIZE_OF_FwOpcodeType = SIZE_OF_FwIdType  @< Size of FwOpcodeType in bytes

@ The type of a parameter identifier
type FwPrmIdType = FwIdType
constant SIZE_OF_FwPrmIdType = SIZE_OF_FwIdType  @< Size of FwPrmIdType in bytes

@ The type used to serialize a size value
dictionary type FwSizeStoreType = U16

@ The type used to serialize a time context value
dictionary type FwTimeContextStoreType = U8

@ The type of a telemetry packet identifier
type FwTlmPacketizeIdType = U16

@ The type of a trace identifier
type FwTraceIdType = U32

@ The type used to serialize a C++ enumeration constant
@ FPP enumerations are serialized according to their representation types
type FwEnumStoreType = I32

@ The type used to serialize a time base value
type FwTimeBaseStoreType = U16

@ Define enumeration for Time base types
dictionary enum TimeBase : FwTimeBaseStoreType {
    TB_NONE = 0              @< No time base has been established (Required)
    TB_PROC_TIME = 1         @< Indicates time is processor cycle time. Not tied to external time
    TB_WORKSTATION_TIME = 2  @< Time as reported on workstation where software is running. For testing. (Required)
    TB_SC_TIME = 3,          @< Time as reported by the spacecraft clock.
    TB_DONT_CARE = 0xFFFF    @< Don't care value for sequences. If FwTimeBaseStoreType is changed, value should be changed (Required)
} default TB_NONE;

# ======================================================================
# FPP file for configuration of various F Prime framework constants
# ======================================================================

# ---------------------------------------------------------------------
# Buffer sizes
# ---------------------------------------------------------------------

@ When dumping the contents of the registry, this specifies the size of the buffer used to store object names.
@ Should be >= FW_OBJ_NAME_BUFFER_SIZE.
constant FW_OBJ_SIMPLE_REG_BUFF_SIZE = 255

@ Specifies the size of the string holding the queue name for queues
constant FW_QUEUE_NAME_BUFFER_SIZE = 80

@ Specifies the size of the string holding the task name for active components and tasks
constant FW_TASK_NAME_BUFFER_SIZE = 80

@ Specifies the size of the buffer that contains a communications packet
constant FW_COM_BUFFER_MAX_SIZE = 512

@ Specifies the size of the buffer attached to state machine signals
constant FW_SM_SIGNAL_BUFFER_MAX_SIZE = 128

@ Specifies the size of the buffer that contains the serialized command arguments
constant FW_CMD_ARG_BUFFER_MAX_SIZE = FW_COM_BUFFER_MAX_SIZE - SIZE_OF_FwOpcodeType - SIZE_OF_FwPacketDescriptorType

@ Specifies the maximum size of a string in a command argument
constant FW_CMD_STRING_MAX_SIZE = 40

@ Specifies the size of the buffer that contains the serialized log arguments
constant FW_LOG_BUFFER_MAX_SIZE = FW_COM_BUFFER_MAX_SIZE - SIZE_OF_FwEventIdType - SIZE_OF_FwPacketDescriptorType

@ Specifies the maximum size of a string in a log event
@ Note: This constant truncates file names in assertion failure event reports
constant FW_LOG_STRING_MAX_SIZE = 80

@ Specifies the size of the buffer that contains the serialized telemetry value
constant FW_TLM_BUFFER_MAX_SIZE = FW_COM_BUFFER_MAX_SIZE - SIZE_OF_FwChanIdType - SIZE_OF_FwPacketDescriptorType

@ Specifies the size of the buffer that contains the serialized telemetry value
constant FW_STATEMENT_ARG_BUFFER_MAX_SIZE = FW_CMD_ARG_BUFFER_MAX_SIZE

@ Specifies the maximum size of a string in a telemetry channel
constant FW_TLM_STRING_MAX_SIZE = 40

@ Specifies the size of the buffer that contains the serialized parameter value
constant FW_PARAM_BUFFER_MAX_SIZE = FW_COM_BUFFER_MAX_SIZE - SIZE_OF_FwPrmIdType - SIZE_OF_FwPacketDescriptorType

@ Specifies the maximum size of a string in a parameter
constant FW_PARAM_STRING_MAX_SIZE = 40

@ Specifies the maximum size of a file downlink chunk
constant FW_FILE_BUFFER_MAX_SIZE = FW_COM_BUFFER_MAX_SIZE

@ Specifies the maximum size of a string in an interface call
constant FW_INTERNAL_INTERFACE_STRING_MAX_SIZE = 80

@ Defines the size of the text log string buffer. Should be large enough for format string and arguments
constant FW_LOG_TEXT_BUFFER_SIZE = 80

@ Configuration for Fw::String
@ Note: FPrimeBasicTypes.hpp needs to be updated to sync enum
constant FW_FIXED_LENGTH_STRING_SIZE = 80

# ---------------------------------------------------------------------
# Other constants
# ---------------------------------------------------------------------

@ For the simple object registry provided with the framework, this specifies how many objects the registry will store.
constant FW_OBJ_SIMPLE_REG_ENTRIES = 500

@ For the simple queue registry provided with the framework, this specifies how many queues the registry will store.
constant FW_QUEUE_SIMPLE_QUEUE_ENTRIES = 100

@ Maximum number of cascading FW_ASSERT check failures before forcing a system assert
constant FW_ASSERT_COUNT_MAX = 10

@ Don't care value for time contexts in sequences
constant FW_CONTEXT_DONT_CARE = 0xFF

@ Value encoded during serialization for boolean true
dictionary constant FW_SERIALIZE_TRUE_VALUE = 0xFF

@ Value encoded during serialization for boolean false
dictionary constant FW_SERIALIZE_FALSE_VALUE = 0x00

module Svc {
    module Fpy {
        @ The maximum number of arguments a sequence can have
        constant MAX_SEQUENCE_ARG_COUNT = 16
        @ The maximum number of statements a sequence can have
        constant MAX_SEQUENCE_STATEMENT_COUNT = 1024
        @ the maximum number of bytes in a stack
        constant MAX_STACK_SIZE = 65535
        @ the maximum number of bytes in a directive
        constant MAX_DIRECTIVE_SIZE = 2048
    }
}
module Fw {
module MemoryAllocation {
    @ Enumeration of the registered memory allocators provided by Fw::MemAllocatorRegistry. This allows system
    @ designers to enumerate the memory functions in their system and configure the Fw::MemAllocatorRegistry to delegate
    @ to the appropriate allocator. 
    enum MemoryAllocatorType : U8 {
        CUSTOM_ALLOCATOR_1 @< SAMPLE: sample allocator subsystem
        # Below this line are required allocators
        SYSTEM @< REQUIRED: required for allocation for memory using a standard system allocator (i.e. the default)
        OS_GENERIC_PRIORITY_QUEUE @< REQUIRED: required for Os::Queue memory allocation when using queues that allocate memory
    }
}
}

# =======================================================================
# FPP file for configuration of various F Prime Platform and Os constants
# =======================================================================

@ Maximum size of a handle for Os::Console
constant FW_CONSOLE_HANDLE_MAX_SIZE = 24

@ Maximum size of a handle for Os::Task
constant FW_TASK_HANDLE_MAX_SIZE = 40

@ Maximum size of a handle for Os::File
constant FW_FILE_HANDLE_MAX_SIZE = 16

@ Maximum size of a handle for Os::Mutex
constant FW_MUTEX_HANDLE_MAX_SIZE = 72

@ Maximum size of a handle for Os::Queue
constant FW_QUEUE_HANDLE_MAX_SIZE = 368

@ Maximum size of a handle for Os::Directory
constant FW_DIRECTORY_HANDLE_MAX_SIZE = 16

@ Maximum size of a handle for Os::FileSystem
constant FW_FILESYSTEM_HANDLE_MAX_SIZE = 16

@ Maximum size of a handle for Os::RawTime
constant FW_RAW_TIME_HANDLE_MAX_SIZE = 56

@ Maximum allowed serialization size for Os::RawTime objects
constant FW_RAW_TIME_SERIALIZATION_MAX_SIZE = 8

@ Maximum size of a handle for Os::CountingSemaphore
constant FW_COUNTING_SEMAPHORE_HANDLE_MAX_SIZE = 48

@ Maximum size of a handle for Os::ConditionVariable
constant FW_CONDITION_VARIABLE_HANDLE_MAX_SIZE = 56

@ Maximum size of a handle for Os::Cpu
constant FW_CPU_HANDLE_MAX_SIZE = 16

@ Maximum size of a handle for Os::Memory
constant FW_MEMORY_HANDLE_MAX_SIZE = 16

@ Alignment of handle storage
constant FW_HANDLE_ALIGNMENT = 8

@ Chunk size for working with files in the OSAL layer
constant FW_FILE_CHUNK_SIZE = 512

# ======================================================================
# FPP file for PolyDb configuration
# ======================================================================

module Svc {

  module PolyDbCfg {

    @ Define a set of PolyDb entries on a project-specific
    @ basis. 
    enum PolyDbEntry: U32 {
      @ Entry 0
      POLYDB_ENTRY_00
      @ Entry 1
      POLYDB_ENTRY_01
      @ Entry 2
      POLYDB_ENTRY_03
      @ Entry 4
      POLYDB_ENTRY_04
      @ Entry 5
      POLYDB_ENTRY_05
      @ Entry 6
      POLYDB_ENTRY_06
      @ Entry 7
      POLYDB_ENTRY_07
      @ Entry 8
      POLYDB_ENTRY_08
      @ Entry 9
      POLYDB_ENTRY_09
    }

  }

}

# ======================================================================
# FPP file for Version configuration
# ======================================================================

module Svc {

  module VersionCfg {

    @ Define a set of Version entries on a project-specific
    @ basis. 
    enum VersionEnum: U32 {
      @ Entry 0
      PROJECT_VERSION_00
      @ Entry 1
      PROJECT_VERSION_01
      @ Entry 2
      PROJECT_VERSION_02
      @ Entry 3
      PROJECT_VERSION_03
      @ Entry 4
      PROJECT_VERSION_04
      @ Entry 5
      PROJECT_VERSION_05
      @ Entry 6
      PROJECT_VERSION_06
      @ Entry 7
      PROJECT_VERSION_07
      @ Entry 8
      PROJECT_VERSION_08
      @ Entry 9
      PROJECT_VERSION_09
    }

  }

}
