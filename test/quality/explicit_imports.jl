using ExplicitImports
using SparkMethodsForDegenerateLagrangianSystems
using Test

# Each name in an ignore tuple carries its owner in a comment.
const NON_PUBLIC_IMPORTS = (
    :LineBreak,  # Markdown
    :Paragraph  # Markdown
)

const NON_OWNER_QUALIFIED = (
    :check_symplecticity,  # RungeKutta (accessed via GeometricIntegrators.SPARK; RungeKutta is not a direct dependency)
    :ntime                # GeometricBase (accessed via GeometricIntegratorsBase; GeometricBase is not a direct dependency)
)

const NON_PUBLIC_QUALIFIED = (
    :Success,                   # GeometricSolutions.ReturnCode
    :T,                         # GeometricSolutions.ReturnCode
    :check_symplecticity,       # RungeKutta (via GeometricIntegrators.SPARK)
    :internal,                  # GeometricIntegratorsBase
    :ntime,                     # GeometricBase (via GeometricIntegratorsBase)
    :symplecticity_conditions  # GeometricIntegratorsBase
)

# `no_implicit_imports = false` because `src/common.jl` uses implicit `using` for plotting,
# integration and tableau names.
test_explicit_imports(
    SparkMethodsForDegenerateLagrangianSystems;
    no_implicit_imports = false,
    all_explicit_imports_are_public = (; ignore = NON_PUBLIC_IMPORTS),
    all_qualified_accesses_via_owners = (; ignore = NON_OWNER_QUALIFIED),
    all_qualified_accesses_are_public = (; ignore = NON_PUBLIC_QUALIFIED)
)
