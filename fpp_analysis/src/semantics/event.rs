use crate::Analysis;
use crate::errors::{SemanticError, SemanticResult};
use crate::semantics::{
    AnonStructType, Format, PrimitiveIntegerValue, RangeBound, RangeType, Type, Value,
};
use fpp_ast::{EventThrottle, Expr, ExprKind, FormalParam, IntegerKind, RangeBoundKind, SpecEvent};
use fpp_core::{Span, Spanned};
use num_bigint::BigInt;
use num_traits::ToPrimitive;
use std::sync::Arc;

/// An FPP event
#[derive(Debug, Clone)]
pub struct Event {
    pub node: Arc<SpecEvent>,
    pub format: Format,
    pub throttle: Option<Throttle>,
}

/// An event ID
pub type EventId = BigInt;

impl Event {
    /// Gets the name of the event
    pub fn get_name(&self) -> &str {
        &self.node.name.data
    }

    /// Gets the location of the event
    pub fn get_loc(&self) -> Span {
        self.node.span()
    }

    /// Creates an event from an event specifier
    pub fn from_spec_event(a: &Analysis, node: &SpecEvent) -> SemanticResult<Event> {
        let loc = node.span();
        let check_ref_params = |params: &[FormalParam]| {
            if Analysis::get_num_ref_params(params) != 0 {
                Err(SemanticError::InvalidEvent {
                    loc,
                    msg: "event may not have ref parameters".to_string(),
                })
            } else {
                Ok(())
            }
        };
        check_ref_params(&node.params)?;
        a.check_displayable_params(&node.params, "type of event is not displayable")?;
        let types: Vec<Arc<Type>> = node
            .params
            .iter()
            .filter_map(|p| a.type_map.get(&p.type_name.node_id).cloned())
            .collect();
        // An invalid format string is reported, and the event has the empty
        // format
        let format = Analysis::compute_format(&node.format, &types).unwrap_or_else(|err| {
            err.emit();
            Format(vec![])
        });
        let throttle = match &node.throttle {
            Some(throttle) => Some(check_event_throttle(a, throttle, loc)?),
            None => None,
        };
        Ok(Event {
            node: Arc::new(node.clone()),
            format,
            throttle,
        })
    }
}

/// A time interval, as used in an event throttle
#[derive(Debug, Clone)]
pub struct TimeInterval {
    pub seconds: i64,
    pub useconds: i32,
}

/// An event throttle
#[derive(Debug, Clone)]
pub struct Throttle {
    pub count: i32,
    pub every: Option<TimeInterval>,
}

/// Gets the time interval of an event throttle.
///
/// Returns `None` when the interval expression has no value, or a value of
/// another type. `CheckExprTypes` has reported that.
fn get_every_interval_value(a: &Analysis, every: &Expr) -> SemanticResult<Option<TimeInterval>> {
    let u32_type = Arc::new(Type::PrimitiveInt(IntegerKind::U32));
    let bound = |n: i32| {
        Some(RangeBound {
            kind: RangeBoundKind::Inclusive,
            node: Arc::new(Expr {
                node_id: every.node_id,
                kind: ExprKind::LiteralInt(n.to_string()),
            }),
            value: Some(Value::PrimitiveInteger(PrimitiveIntegerValue {
                value: n.into(),
                kind: IntegerKind::U32,
            })),
        })
    };
    let useconds_type = Arc::new(Type::Range(Arc::new(RangeType {
        base_type: u32_type.clone(),
        lower: bound(0),
        upper: bound(999_999),
    })));
    let interval_type = Arc::new(Type::AnonStruct(AnonStructType {
        members: vec![
            ("seconds".to_string(), u32_type),
            ("useconds".to_string(), useconds_type),
        ],
    }));
    let Some(value) = a.value_map.get(&every.node_id) else {
        a.skip("the value of an event throttle interval");
        return Ok(None);
    };
    if Type::convert(&value.get_type(), &interval_type).is_err() {
        return Ok(None);
    }
    let value = Analysis::convert_value_to_type(every.span(), value, &interval_type)?;
    let Value::AnonStruct(interval_value) = value else {
        return Ok(None);
    };
    let member = |name: &str| match interval_value.members.get(name) {
        Some(Value::PrimitiveInteger(PrimitiveIntegerValue { value, .. })) => value.to_i64(),
        _ => None,
    };
    let (Some(seconds), Some(useconds)) = (member("seconds"), member("useconds")) else {
        return Ok(None);
    };
    Ok(Some(TimeInterval {
        seconds,
        useconds: useconds as i32,
    }))
}

/// Checks an event throttle
fn check_event_throttle(
    a: &Analysis,
    throttle: &EventThrottle,
    loc: Span,
) -> SemanticResult<Throttle> {
    let count = a.get_nonnegative_int_value(throttle.count.node_id, throttle.count.span())?;
    if count == 0 {
        return Err(SemanticError::InvalidEvent {
            loc,
            msg: "event throttle count must be greater than zero".to_string(),
        });
    }
    let every = match &throttle.every {
        Some(every) => get_every_interval_value(a, every)?,
        None => None,
    };
    Ok(Throttle {
        count: count as i32,
        every,
    })
}
