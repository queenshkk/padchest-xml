declare variable $labelRecherche external := "pneumonia";

for $patient in db:get("PadChest")//Patient

let $labels :=
    for $image in $patient/Etude/Image
    for $label in tokenize(
        translate(string($image/Labels), "[]'", ""),
        ","
    )
    return normalize-space($label)

where normalize-space($labelRecherche) != ""
  and lower-case(normalize-space($labelRecherche)) != "nan"
  and $labels = normalize-space($labelRecherche)

order by $patient/Naissance empty greatest

return concat(
    $patient/@id,
    " : ",
    if ($patient/Naissance)
    then string($patient/Naissance)
    else "naissance inconnue"
)