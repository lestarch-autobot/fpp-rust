// ======================================================================
// \title  Big.hpp
// \author [user name]
// \brief  hpp file for Big component implementation class
// ======================================================================

#ifndef Big_HPP
#define Big_HPP

#include "[ local path prefix ]/BigComponentAc.hpp"

class Big final :
  public BigComponentBase
{

  public:

    // ----------------------------------------------------------------------
    // Component construction and destruction
    // ----------------------------------------------------------------------

    //! Construct Big object
    Big(
        const char* const compName //!< The component name
    );

    //! Destroy Big object
    ~Big();

  private:

    // ----------------------------------------------------------------------
    // Handler implementations for typed input ports
    // ----------------------------------------------------------------------

    //! Handler implementation for a0
    void a0_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a1
    void a1_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a10
    void a10_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a100
    void a100_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a101
    void a101_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a102
    void a102_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a103
    void a103_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a104
    void a104_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a105
    void a105_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a106
    void a106_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a107
    void a107_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a108
    void a108_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a109
    void a109_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a11
    void a11_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a110
    void a110_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a111
    void a111_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a112
    void a112_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a113
    void a113_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a114
    void a114_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a115
    void a115_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a116
    void a116_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a117
    void a117_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a118
    void a118_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a119
    void a119_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a12
    void a12_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a120
    void a120_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a121
    void a121_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a122
    void a122_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a123
    void a123_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a124
    void a124_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a125
    void a125_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a126
    void a126_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a127
    void a127_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a128
    void a128_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a129
    void a129_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a13
    void a13_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a130
    void a130_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a131
    void a131_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a132
    void a132_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a133
    void a133_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a134
    void a134_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a135
    void a135_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a136
    void a136_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a137
    void a137_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a138
    void a138_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a139
    void a139_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a14
    void a14_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a140
    void a140_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a141
    void a141_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a142
    void a142_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a143
    void a143_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a144
    void a144_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a145
    void a145_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a146
    void a146_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a147
    void a147_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a148
    void a148_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a149
    void a149_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a15
    void a15_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a16
    void a16_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a17
    void a17_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a18
    void a18_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a19
    void a19_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a2
    void a2_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a20
    void a20_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a21
    void a21_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a22
    void a22_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a23
    void a23_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a24
    void a24_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a25
    void a25_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a26
    void a26_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a27
    void a27_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a28
    void a28_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a29
    void a29_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a3
    void a3_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a30
    void a30_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a31
    void a31_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a32
    void a32_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a33
    void a33_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a34
    void a34_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a35
    void a35_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a36
    void a36_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a37
    void a37_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a38
    void a38_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a39
    void a39_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a4
    void a4_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a40
    void a40_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a41
    void a41_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a42
    void a42_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a43
    void a43_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a44
    void a44_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a45
    void a45_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a46
    void a46_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a47
    void a47_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a48
    void a48_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a49
    void a49_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a5
    void a5_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a50
    void a50_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a51
    void a51_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a52
    void a52_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a53
    void a53_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a54
    void a54_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a55
    void a55_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a56
    void a56_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a57
    void a57_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a58
    void a58_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a59
    void a59_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a6
    void a6_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a60
    void a60_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a61
    void a61_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a62
    void a62_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a63
    void a63_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a64
    void a64_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a65
    void a65_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a66
    void a66_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a67
    void a67_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a68
    void a68_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a69
    void a69_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a7
    void a7_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a70
    void a70_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a71
    void a71_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a72
    void a72_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a73
    void a73_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a74
    void a74_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a75
    void a75_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a76
    void a76_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a77
    void a77_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a78
    void a78_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a79
    void a79_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a8
    void a8_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a80
    void a80_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a81
    void a81_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a82
    void a82_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a83
    void a83_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a84
    void a84_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a85
    void a85_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a86
    void a86_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a87
    void a87_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a88
    void a88_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a89
    void a89_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a9
    void a9_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a90
    void a90_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a91
    void a91_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a92
    void a92_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a93
    void a93_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a94
    void a94_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a95
    void a95_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a96
    void a96_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a97
    void a97_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a98
    void a98_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for a99
    void a99_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g0
    void g0_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g1
    void g1_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g10
    void g10_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g100
    void g100_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g101
    void g101_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g102
    void g102_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g103
    void g103_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g104
    void g104_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g105
    void g105_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g106
    void g106_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g107
    void g107_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g108
    void g108_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g109
    void g109_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g11
    void g11_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g110
    void g110_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g111
    void g111_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g112
    void g112_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g113
    void g113_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g114
    void g114_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g115
    void g115_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g116
    void g116_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g117
    void g117_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g118
    void g118_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g119
    void g119_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g12
    void g12_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g120
    void g120_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g121
    void g121_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g122
    void g122_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g123
    void g123_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g124
    void g124_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g125
    void g125_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g126
    void g126_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g127
    void g127_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g128
    void g128_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g129
    void g129_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g13
    void g13_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g130
    void g130_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g131
    void g131_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g132
    void g132_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g133
    void g133_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g134
    void g134_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g135
    void g135_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g136
    void g136_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g137
    void g137_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g138
    void g138_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g139
    void g139_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g14
    void g14_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g140
    void g140_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g141
    void g141_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g142
    void g142_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g143
    void g143_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g144
    void g144_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g145
    void g145_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g146
    void g146_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g147
    void g147_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g148
    void g148_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g149
    void g149_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g15
    void g15_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g16
    void g16_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g17
    void g17_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g18
    void g18_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g19
    void g19_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g2
    void g2_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g20
    void g20_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g21
    void g21_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g22
    void g22_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g23
    void g23_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g24
    void g24_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g25
    void g25_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g26
    void g26_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g27
    void g27_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g28
    void g28_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g29
    void g29_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g3
    void g3_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g30
    void g30_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g31
    void g31_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g32
    void g32_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g33
    void g33_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g34
    void g34_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g35
    void g35_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g36
    void g36_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g37
    void g37_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g38
    void g38_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g39
    void g39_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g4
    void g4_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g40
    void g40_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g41
    void g41_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g42
    void g42_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g43
    void g43_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g44
    void g44_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g45
    void g45_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g46
    void g46_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g47
    void g47_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g48
    void g48_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g49
    void g49_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g5
    void g5_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g50
    void g50_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g51
    void g51_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g52
    void g52_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g53
    void g53_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g54
    void g54_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g55
    void g55_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g56
    void g56_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g57
    void g57_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g58
    void g58_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g59
    void g59_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g6
    void g6_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g60
    void g60_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g61
    void g61_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g62
    void g62_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g63
    void g63_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g64
    void g64_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g65
    void g65_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g66
    void g66_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g67
    void g67_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g68
    void g68_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g69
    void g69_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g7
    void g7_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g70
    void g70_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g71
    void g71_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g72
    void g72_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g73
    void g73_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g74
    void g74_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g75
    void g75_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g76
    void g76_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g77
    void g77_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g78
    void g78_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g79
    void g79_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g8
    void g8_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g80
    void g80_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g81
    void g81_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g82
    void g82_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g83
    void g83_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g84
    void g84_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g85
    void g85_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g86
    void g86_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g87
    void g87_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g88
    void g88_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g89
    void g89_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g9
    void g9_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g90
    void g90_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g91
    void g91_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g92
    void g92_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g93
    void g93_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g94
    void g94_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g95
    void g95_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g96
    void g96_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g97
    void g97_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g98
    void g98_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for g99
    void g99_handler(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Handler implementation for s0
    U32 s0_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s1
    U32 s1_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s10
    U32 s10_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s100
    U32 s100_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s101
    U32 s101_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s102
    U32 s102_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s103
    U32 s103_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s104
    U32 s104_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s105
    U32 s105_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s106
    U32 s106_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s107
    U32 s107_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s108
    U32 s108_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s109
    U32 s109_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s11
    U32 s11_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s110
    U32 s110_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s111
    U32 s111_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s112
    U32 s112_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s113
    U32 s113_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s114
    U32 s114_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s115
    U32 s115_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s116
    U32 s116_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s117
    U32 s117_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s118
    U32 s118_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s119
    U32 s119_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s12
    U32 s12_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s120
    U32 s120_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s121
    U32 s121_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s122
    U32 s122_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s123
    U32 s123_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s124
    U32 s124_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s125
    U32 s125_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s126
    U32 s126_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s127
    U32 s127_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s128
    U32 s128_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s129
    U32 s129_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s13
    U32 s13_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s130
    U32 s130_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s131
    U32 s131_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s132
    U32 s132_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s133
    U32 s133_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s134
    U32 s134_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s135
    U32 s135_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s136
    U32 s136_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s137
    U32 s137_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s138
    U32 s138_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s139
    U32 s139_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s14
    U32 s14_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s140
    U32 s140_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s141
    U32 s141_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s142
    U32 s142_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s143
    U32 s143_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s144
    U32 s144_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s145
    U32 s145_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s146
    U32 s146_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s147
    U32 s147_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s148
    U32 s148_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s149
    U32 s149_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s15
    U32 s15_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s16
    U32 s16_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s17
    U32 s17_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s18
    U32 s18_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s19
    U32 s19_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s2
    U32 s2_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s20
    U32 s20_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s21
    U32 s21_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s22
    U32 s22_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s23
    U32 s23_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s24
    U32 s24_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s25
    U32 s25_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s26
    U32 s26_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s27
    U32 s27_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s28
    U32 s28_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s29
    U32 s29_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s3
    U32 s3_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s30
    U32 s30_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s31
    U32 s31_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s32
    U32 s32_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s33
    U32 s33_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s34
    U32 s34_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s35
    U32 s35_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s36
    U32 s36_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s37
    U32 s37_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s38
    U32 s38_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s39
    U32 s39_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s4
    U32 s4_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s40
    U32 s40_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s41
    U32 s41_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s42
    U32 s42_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s43
    U32 s43_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s44
    U32 s44_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s45
    U32 s45_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s46
    U32 s46_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s47
    U32 s47_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s48
    U32 s48_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s49
    U32 s49_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s5
    U32 s5_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s50
    U32 s50_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s51
    U32 s51_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s52
    U32 s52_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s53
    U32 s53_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s54
    U32 s54_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s55
    U32 s55_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s56
    U32 s56_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s57
    U32 s57_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s58
    U32 s58_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s59
    U32 s59_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s6
    U32 s6_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s60
    U32 s60_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s61
    U32 s61_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s62
    U32 s62_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s63
    U32 s63_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s64
    U32 s64_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s65
    U32 s65_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s66
    U32 s66_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s67
    U32 s67_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s68
    U32 s68_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s69
    U32 s69_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s7
    U32 s7_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s70
    U32 s70_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s71
    U32 s71_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s72
    U32 s72_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s73
    U32 s73_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s74
    U32 s74_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s75
    U32 s75_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s76
    U32 s76_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s77
    U32 s77_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s78
    U32 s78_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s79
    U32 s79_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s8
    U32 s8_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s80
    U32 s80_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s81
    U32 s81_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s82
    U32 s82_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s83
    U32 s83_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s84
    U32 s84_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s85
    U32 s85_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s86
    U32 s86_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s87
    U32 s87_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s88
    U32 s88_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s89
    U32 s89_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s9
    U32 s9_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s90
    U32 s90_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s91
    U32 s91_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s92
    U32 s92_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s93
    U32 s93_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s94
    U32 s94_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s95
    U32 s95_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s96
    U32 s96_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s97
    U32 s97_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s98
    U32 s98_handler(
        FwIndexType portNum //!< The port number
    ) override;

    //! Handler implementation for s99
    U32 s99_handler(
        FwIndexType portNum //!< The port number
    ) override;

  private:

    // ----------------------------------------------------------------------
    // Handler implementations for commands
    // ----------------------------------------------------------------------

    //! Handler implementation for command C0
    void C0_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C1
    void C1_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C2
    void C2_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C3
    void C3_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C4
    void C4_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C5
    void C5_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C6
    void C6_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C7
    void C7_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C8
    void C8_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C9
    void C9_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C10
    void C10_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C11
    void C11_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C12
    void C12_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C13
    void C13_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C14
    void C14_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C15
    void C15_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C16
    void C16_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C17
    void C17_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C18
    void C18_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C19
    void C19_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C20
    void C20_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C21
    void C21_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C22
    void C22_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C23
    void C23_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C24
    void C24_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C25
    void C25_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C26
    void C26_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C27
    void C27_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C28
    void C28_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C29
    void C29_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C30
    void C30_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C31
    void C31_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C32
    void C32_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C33
    void C33_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C34
    void C34_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C35
    void C35_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C36
    void C36_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C37
    void C37_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C38
    void C38_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C39
    void C39_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C40
    void C40_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C41
    void C41_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C42
    void C42_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C43
    void C43_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C44
    void C44_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C45
    void C45_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C46
    void C46_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C47
    void C47_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C48
    void C48_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C49
    void C49_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C50
    void C50_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C51
    void C51_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C52
    void C52_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C53
    void C53_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C54
    void C54_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C55
    void C55_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C56
    void C56_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C57
    void C57_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C58
    void C58_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C59
    void C59_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C60
    void C60_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C61
    void C61_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C62
    void C62_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C63
    void C63_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C64
    void C64_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C65
    void C65_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C66
    void C66_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C67
    void C67_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C68
    void C68_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C69
    void C69_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C70
    void C70_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C71
    void C71_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C72
    void C72_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C73
    void C73_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C74
    void C74_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C75
    void C75_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C76
    void C76_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C77
    void C77_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C78
    void C78_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C79
    void C79_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C80
    void C80_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C81
    void C81_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C82
    void C82_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C83
    void C83_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C84
    void C84_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C85
    void C85_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C86
    void C86_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C87
    void C87_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C88
    void C88_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C89
    void C89_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C90
    void C90_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C91
    void C91_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C92
    void C92_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C93
    void C93_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C94
    void C94_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C95
    void C95_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C96
    void C96_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C97
    void C97_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C98
    void C98_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C99
    void C99_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C100
    void C100_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C101
    void C101_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C102
    void C102_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C103
    void C103_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C104
    void C104_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C105
    void C105_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C106
    void C106_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C107
    void C107_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C108
    void C108_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C109
    void C109_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C110
    void C110_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C111
    void C111_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C112
    void C112_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C113
    void C113_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C114
    void C114_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C115
    void C115_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C116
    void C116_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C117
    void C117_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C118
    void C118_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C119
    void C119_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C120
    void C120_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C121
    void C121_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C122
    void C122_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C123
    void C123_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C124
    void C124_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C125
    void C125_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C126
    void C126_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C127
    void C127_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C128
    void C128_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C129
    void C129_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C130
    void C130_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C131
    void C131_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C132
    void C132_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C133
    void C133_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C134
    void C134_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C135
    void C135_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C136
    void C136_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C137
    void C137_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C138
    void C138_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C139
    void C139_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C140
    void C140_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C141
    void C141_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C142
    void C142_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C143
    void C143_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C144
    void C144_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C145
    void C145_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C146
    void C146_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U32 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C147
    void C147_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U64 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C148
    void C148_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U8 a,
        const Fw::CmdStringArg& s
    ) override;

    //! Handler implementation for command C149
    void C149_cmdHandler(
        FwOpcodeType opCode, //!< The opcode
        U32 cmdSeq, //!< The command sequence number
        U16 a,
        const Fw::CmdStringArg& s
    ) override;

  private:

    // ----------------------------------------------------------------------
    // Handler implementations for user-defined internal interfaces
    // ----------------------------------------------------------------------

    //! Handler implementation for i0
    void i0_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i1
    void i1_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i10
    void i10_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i100
    void i100_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i101
    void i101_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i102
    void i102_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i103
    void i103_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i104
    void i104_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i105
    void i105_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i106
    void i106_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i107
    void i107_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i108
    void i108_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i109
    void i109_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i11
    void i11_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i110
    void i110_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i111
    void i111_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i112
    void i112_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i113
    void i113_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i114
    void i114_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i115
    void i115_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i116
    void i116_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i117
    void i117_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i118
    void i118_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i119
    void i119_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i12
    void i12_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i120
    void i120_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i121
    void i121_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i122
    void i122_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i123
    void i123_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i124
    void i124_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i125
    void i125_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i126
    void i126_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i127
    void i127_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i128
    void i128_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i129
    void i129_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i13
    void i13_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i130
    void i130_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i131
    void i131_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i132
    void i132_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i133
    void i133_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i134
    void i134_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i135
    void i135_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i136
    void i136_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i137
    void i137_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i138
    void i138_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i139
    void i139_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i14
    void i14_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i140
    void i140_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i141
    void i141_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i142
    void i142_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i143
    void i143_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i144
    void i144_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i145
    void i145_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i146
    void i146_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i147
    void i147_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i148
    void i148_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i149
    void i149_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i15
    void i15_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i16
    void i16_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i17
    void i17_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i18
    void i18_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i19
    void i19_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i2
    void i2_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i20
    void i20_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i21
    void i21_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i22
    void i22_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i23
    void i23_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i24
    void i24_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i25
    void i25_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i26
    void i26_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i27
    void i27_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i28
    void i28_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i29
    void i29_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i3
    void i3_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i30
    void i30_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i31
    void i31_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i32
    void i32_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i33
    void i33_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i34
    void i34_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i35
    void i35_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i36
    void i36_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i37
    void i37_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i38
    void i38_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i39
    void i39_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i4
    void i4_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i40
    void i40_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i41
    void i41_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i42
    void i42_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i43
    void i43_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i44
    void i44_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i45
    void i45_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i46
    void i46_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i47
    void i47_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i48
    void i48_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i49
    void i49_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i5
    void i5_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i50
    void i50_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i51
    void i51_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i52
    void i52_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i53
    void i53_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i54
    void i54_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i55
    void i55_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i56
    void i56_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i57
    void i57_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i58
    void i58_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i59
    void i59_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i6
    void i6_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i60
    void i60_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i61
    void i61_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i62
    void i62_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i63
    void i63_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i64
    void i64_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i65
    void i65_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i66
    void i66_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i67
    void i67_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i68
    void i68_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i69
    void i69_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i7
    void i7_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i70
    void i70_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i71
    void i71_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i72
    void i72_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i73
    void i73_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i74
    void i74_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i75
    void i75_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i76
    void i76_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i77
    void i77_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i78
    void i78_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i79
    void i79_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i8
    void i8_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i80
    void i80_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i81
    void i81_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i82
    void i82_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i83
    void i83_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i84
    void i84_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i85
    void i85_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i86
    void i86_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i87
    void i87_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i88
    void i88_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i89
    void i89_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i9
    void i9_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i90
    void i90_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i91
    void i91_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i92
    void i92_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i93
    void i93_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i94
    void i94_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i95
    void i95_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i96
    void i96_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i97
    void i97_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i98
    void i98_internalInterfaceHandler(U8 a) override;

    //! Handler implementation for i99
    void i99_internalInterfaceHandler(U8 a) override;

  private:

    // ----------------------------------------------------------------------
    // Overflow hook implementations for typed input ports
    // ----------------------------------------------------------------------

    //! Overflow hook implementation for a103
    void a103_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a107
    void a107_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a11
    void a11_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a111
    void a111_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a115
    void a115_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a119
    void a119_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a123
    void a123_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a127
    void a127_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a131
    void a131_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a135
    void a135_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a139
    void a139_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a143
    void a143_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a147
    void a147_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a15
    void a15_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a19
    void a19_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a23
    void a23_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a27
    void a27_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a3
    void a3_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a31
    void a31_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a35
    void a35_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a39
    void a39_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a43
    void a43_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a47
    void a47_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a51
    void a51_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a55
    void a55_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a59
    void a59_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a63
    void a63_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a67
    void a67_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a7
    void a7_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a71
    void a71_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a75
    void a75_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a79
    void a79_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a83
    void a83_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a87
    void a87_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a91
    void a91_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a95
    void a95_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

    //! Overflow hook implementation for a99
    void a99_overflowHook(
        FwIndexType portNum, //!< The port number
        U32 a
    ) override;

};

#endif
