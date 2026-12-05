using Documenter, LibOQS

makedocs(sitename = "LibOQS.jl", modules = [LibOQS],
         format = Documenter.HTML(canonical = "https://randsley.github.io/LibOQS.jl/stable/"),
         pages = ["Home" => "index.md"])

deploydocs(repo = "github.com/randsley/LibOQS.jl.git", devbranch = "main")
