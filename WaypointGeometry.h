#ifndef WAYPOINTGEOMETRY_H
#define WAYPOINTGEOMETRY_H

#include <QQuick3DGeometry>
#include <QVector3D>
#include <QList>
#include <QVariantList>
#include <QtQml/qqml.h>

class WaypointGeometry : public QQuick3DGeometry
{
 Q_OBJECT
 QML_NAMED_ELEMENT(WaypointGeometry)
public:
 explicit WaypointGeometry(QQuick3DObject *parent = nullptr);

 Q_INVOKABLE void addPointsList(const QVariantList &pts);
 Q_INVOKABLE void clear();

private:
 void updateData();
 QList<QVector3D> m_points;
 QByteArray m_vertexData;
QVector3D m_minBounds;
 QVector3D m_maxBounds;
};

#endif // WAYPOINTGEOMETRY_H
