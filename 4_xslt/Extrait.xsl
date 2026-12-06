<?xml version="1.0" encoding="UTF-8"?>

<xsl:stylesheet version="2.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

    <xsl:output method="xml" encoding="UTF-8" indent="yes"
                doctype-system="2_structure/PadChest.dtd"/>

    <xsl:template match="/">
        <xsl:variable name="images"
                      select="(/PadChest/Patient/Etude/Image)[position() &lt;= 200]"/>

        <PadChest>
            <Rapports>
                <xsl:copy-of select="/PadChest/Rapports/Rapport[@id = $images/@rapportRef]"/>
            </Rapports>

            <xsl:for-each select="$images/../..">
                <Patient>
                    <xsl:copy-of select="@* | Naissance | Sexe"/>

                    <xsl:for-each select="Etude[Image intersect $images]">
                        <Etude>
                            <xsl:copy-of select="@*"/>
                            <xsl:copy-of select="Image intersect $images"/>
                        </Etude>
                    </xsl:for-each>
                </Patient>
            </xsl:for-each>
        </PadChest>
    </xsl:template>

</xsl:stylesheet>