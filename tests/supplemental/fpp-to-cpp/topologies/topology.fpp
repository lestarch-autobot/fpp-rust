module M {

  @ An active instance with every option
  instance a1: N.Active base id 0x100 \
    type "N::ActiveImpl" \
    at "impl/ActiveImpl.hpp" \
    queue size queueSize \
    stack size 4096 \
    priority 30 \
    cpu 2 \
  {
    phase Phases.configConstants """
    enum { X = 1 };
    """
    phase Phases.configObjects """
    U32 object = 0;
    """
    phase Phases.instances """
    N::ActiveImpl a1(FW_OPTIONAL_NAME("special"), 3);
    """
    phase Phases.initComponents """
    M::a1.init(QueueSizes::M_a1, InstanceIds::M_a1, ConfigConstants::M_a1::X);
    """
    phase Phases.configComponents """
    M::a1.configure(ConfigObjects::M_a1::object);
    """
    phase Phases.regCommands """
    M::a1.regCommandsSpecial();
    """
    phase Phases.readParameters """
    M::a1.readParamFile();
    """
    phase Phases.loadParameters """
    M::a1.loadParamsSpecial();
    """
    phase Phases.startTasks """
    M::a1.startSpecial();
    """
    phase Phases.stopTasks """
    M::a1.stopSpecial();
    """
    phase Phases.freeThreads """
    M::a1.freeSpecial();
    """
    phase Phases.tearDownComponents """
    M::a1.tearDown();
    """
    phase Phases.deinitComponents """
    M::a1.deinitSpecial();
    """
  }

  @ An active instance with the minimum of options
  instance a2: N.Active base id 0x200 \
    queue size 20

  @ An active instance with a priority and no stack size
  instance a3: N.Active base id 0x300 \
    queue size 30 \
    priority 5

  module Inner {

    @ A queued instance
    instance q1: N.Queued base id 0x400 \
      queue size 5

    instance q2: N.Queued base id 0x500 \
      queue size 5

  }

  instance p: N.Passive base id 0x600

  instance $health: Svc.Health base id 0x700

  @ A topology that is not a deployment
  topology Sub {
    instance a2
    instance Inner.q1
    connections Sub {
      a2.typedOut[1] -> Inner.q1.typedIn[1]
      a2.serialOut -> Inner.q1.serialIn
    }
  }

  @ A deployment with patterns, an import and telemetry packets
  deployment topology Main {

    import Sub

    instance a1
    instance a3
    instance Inner.q2
    instance p
    instance $health

    command connections instance p
    event connections instance p
    text event connections instance p
    telemetry connections instance p
    time connections instance p
    param connections instance p
    health connections instance $health {
      a1
      Inner.q1
    }

    connections Sched {
      p.schedOut[0] -> a1.schedIn[1]
      p.schedOut[1] -> a2.schedIn
      p.schedOut[2] -> Inner.q1.schedIn
      p.schedOut[3] -> a3.schedIn[0]
    }

    connections Typed {
      a1.typedOut[0] -> p.typedIn
      a1.typedOut[2] -> Inner.q1.typedIn[0]
      a3.dataOut -> p.serialIn[1]
      a1.dataOut -> p.dataIn
      a1.serialOut[1] -> p.serialIn[0]
      a3.serialOut -> p.dataIn
      Inner.q1.serialOut -> Inner.q2.serialIn
      Inner.q2.serialOut -> Inner.q1.dataIn
    }

    @ Many channels, some omitted
    telemetry packets Packets {

      packet Second id 7 group 2 {
        Inner.q1.T6
        a3.T1
        a1.T5
        a1.T1
        a1.T6
        a3.T2
        a3.T3
        a3.T4
        a3.T5
        a3.T6
      }

      packet First group 1 {
        a1.T2
        a1.T3
        a1.T4
        Inner.q2.T1
        Inner.q2.T2
        Inner.q2.T3
        Inner.q2.T4
        Inner.q2.T5
        Inner.q2.T6
        Inner.q1.T1
        Inner.q1.T2
        Inner.q1.T3
        Inner.q1.T4
        Inner.q1.T5
      }

      packet Empty id 0x20 group 0 {

      }

    } omit {
      a2.T4
      a2.T1
      a2.T6
      a2.T3
      a2.T5
      a2.T2
    }

    @ A second packet set with nothing omitted
    telemetry packets All {
      packet P group 0 {
        Inner.q2.T6
        Inner.q2.T5
        Inner.q2.T4
        Inner.q2.T3
        Inner.q2.T2
        Inner.q2.T1
        a3.T6
        a3.T5
        a3.T4
        a3.T3
        a3.T2
        a3.T1
        a1.T6
        a1.T5
        a1.T4
        a1.T3
        a1.T2
        a1.T1
        Inner.q1.T6
        Inner.q1.T5
        Inner.q1.T4
        Inner.q1.T3
        Inner.q1.T2
        Inner.q1.T1
        a2.T6
        a2.T5
        a2.T4
        a2.T3
        a2.T2
        a2.T1
      }
    }

  }

}

@ A deployment outside every module, with unconnected instances
deployment topology Bare {
  instance M.a2
  instance M.Inner.q1
}
