#include "WaypointGeometry.h"
#include <QByteArray>
#include <cmath>

WaypointGeometry::WaypointGeometry(QQuick3DObject *parent) : QQuick3DGeometry(parent)
{addAttribute(QQuick3DGeometry::Attribute::PositionSemantic, 0, QQuick3DGeometry::Attribute::F32Type);
// CRITICAL DIFFERENCE: This renders distinct dots instead of a line
setPrimitiveType(QQuick3DGeometry::PrimitiveType::Points);
setStride(3 * sizeof(float));
}

void WaypointGeometry::clear()
{
 m_points.clear();
 m_vertexData.clear();
 setVertexData(m_vertexData);
 setBounds(QVector3D(0,0,0), QVector3D(0,0,0));
 update();
}

void WaypointGeometry::addPointsList(const QVariantList &pts)
{
 if (pts.isEmpty()) return;

 int newPointsCount = pts.size() / 3;
int oldByteSize = m_vertexData.size();
 int additionalBytes = newPointsCount * 3 * sizeof(float);

 m_vertexData.resize(oldByteSize + additionalBytes);
 float *p = reinterpret_cast<float *>(m_vertexData.data() + oldByteSize);

 bool isFirstPoint = m_points.isEmpty();

for (int i = 0; i < pts.size(); i += 3) {
     float x = pts[i].toFloat();
     float y = pts[i+1].toFloat();
     float z = pts[i+2].toFloat();

     *p++ = x; *p++ = y; *p++ = z;
     m_points.append(QVector3D(x, y, z));

     if (isFirstPoint && i == 0) {
         m_minBounds = QVector3D(x, y, z);
         m_maxBounds = QVector3D(x, y, z);
    } else {
         m_minBounds.setX(std::min(m_minBounds.x(), x));
         m_minBounds.setY(std::min(m_minBounds.y(), y));
         m_minBounds.setZ(std::min(m_minBounds.z(), z));
         m_maxBounds.setX(std::max(m_maxBounds.x(), x));
         m_maxBounds.setY(std::max(m_maxBounds.y(), y));
         m_maxBounds.setZ(std::max(m_maxBounds.z(), z));
    }
 }

setVertexData(m_vertexData);
 setBounds(m_minBounds, m_maxBounds);
 update();
}