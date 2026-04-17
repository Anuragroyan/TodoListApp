//
//  DashbboardView.swift
//  TodoList
//
//  Created by Dungeon_master on 29/06/25.
//

import SwiftUI
import Charts

struct DashbboardView: View {
    var todos: [Todo]

    var total: Int { todos.count }
    var completed: Int { todos.filter { $0.isCompleted }.count }
    var pending: Int { total - completed }
    var completionRate: Double {
        total == 0 ? 0 : Double(completed) / Double(total)
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {

                    // ── Stat Cards ───────────────────────────────────────
                    HStack(spacing: 10) {
                        statCard(value: total, label: "TOTAL",
                                 bg: Color(.systemBackground),
                                 textColor: Color(.label))
                        statCard(value: completed, label: "DONE",
                                 bg: Color.green.opacity(0.12),
                                 textColor: .green)
                        statCard(value: pending, label: "PENDING",
                                 bg: Color.orange.opacity(0.12),
                                 textColor: .orange)
                    }

                    // ── Completion Rate ──────────────────────────────────
                    VStack(alignment: .leading, spacing: 10) {
                        sectionHeader("COMPLETION RATE")

                        HStack {
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 999)
                                        .fill(Color(.systemFill))
                                        .frame(height: 8)
                                    RoundedRectangle(cornerRadius: 999)
                                        .fill(Color.green)
                                        .frame(
                                            width: geo.size.width * CGFloat(completionRate),
                                            height: 8
                                        )
                                        .animation(.spring(response: 0.6), value: completionRate)
                                }
                            }
                            .frame(height: 8)

                            Text("\(Int(completionRate * 100))%")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(.label))
                                .frame(width: 40, alignment: .trailing)
                        }

                        Text("\(completed) of \(total) tasks completed")
                            .font(.system(size: 13))
                            .foregroundColor(Color(.secondaryLabel))
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // ── Bar Chart ────────────────────────────────────────
                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeader("TASK BREAKDOWN")

                        Chart {
                            BarMark(
                                x: .value("Status", "Completed"),
                                y: .value("Count", completed)
                            )
                            .foregroundStyle(Color.green)
                            .cornerRadius(8)

                            BarMark(
                                x: .value("Status", "Pending"),
                                y: .value("Count", pending)
                            )
                            .foregroundStyle(Color.orange)
                            .cornerRadius(8)
                        }
                        .frame(height: 160)
                        .chartYAxis {
                            AxisMarks(position: .leading) { value in
                                AxisValueLabel()
                                    .font(.system(size: 11))
                                    .foregroundStyle(Color(.secondaryLabel))
                                AxisGridLine()
                                    .foregroundStyle(Color(.separator).opacity(0.4))
                            }
                        }
                        .chartXAxis {
                            AxisMarks { value in
                                AxisValueLabel()
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(Color(.secondaryLabel))
                            }
                        }    
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // ── Donut Chart ──────────────────────────────────────
                    // ── Task Illustration Card ───────────────────────────────
                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeader("PROGRESS SNAPSHOT")

                        HStack(spacing: 16) {

                            // User + Task Icon Illustration
                            ZStack {
                                Circle()
                                    .fill(Color(.systemIndigo).opacity(0.10))
                                    .frame(width: 90, height: 90)

                                VStack(spacing: 0) {
                                    // Head
                                    Circle()
                                        .fill(Color.indigo.opacity(0.85))
                                        .frame(width: 22, height: 22)

                                    // Body with clipboard
                                    ZStack(alignment: .center) {
                                        // Body shape
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.indigo.opacity(0.85))
                                            .frame(width: 34, height: 26)

                                        // Clipboard/checklist overlay
                                        VStack(spacing: 3) {
                                            HStack(spacing: 4) {
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 7, weight: .bold))
                                                    .foregroundColor(.white)
                                                RoundedRectangle(cornerRadius: 2)
                                                    .fill(Color.white.opacity(0.6))
                                                    .frame(width: 12, height: 2)
                                            }
                                            HStack(spacing: 4) {
                                                Circle()
                                                    .fill(Color.white.opacity(0.4))
                                                    .frame(width: 5, height: 5)
                                                RoundedRectangle(cornerRadius: 2)
                                                    .fill(Color.white.opacity(0.4))
                                                    .frame(width: 12, height: 2)
                                            }
                                            HStack(spacing: 4) {
                                                Circle()
                                                    .fill(Color.white.opacity(0.4))
                                                    .frame(width: 5, height: 5)
                                                RoundedRectangle(cornerRadius: 2)
                                                    .fill(Color.white.opacity(0.4))
                                                    .frame(width: 12, height: 2)
                                            }
                                        }
                                    }
                                }

                                // Floating green badge — completed count
                                VStack {
                                    HStack {
                                        Spacer()
                                        ZStack {
                                            Circle()
                                                .fill(Color.green)
                                                .frame(width: 24, height: 24)
                                                .shadow(color: .green.opacity(0.3), radius: 4)
                                            Text("\(completed)")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                    Spacer()
                                }
                                .frame(width: 90, height: 90)

                                // Floating orange badge — pending count
                                VStack {
                                    Spacer()
                                    HStack {
                                        Spacer()
                                        ZStack {
                                            Circle()
                                                .fill(Color.orange)
                                                .frame(width: 24, height: 24)
                                                .shadow(color: .orange.opacity(0.3), radius: 4)
                                            Text("\(pending)")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                }
                                .frame(width: 90, height: 90)
                            }
                            .frame(width: 90, height: 90)

                            // Legend
                            VStack(alignment: .leading, spacing: 10) {
                                legendItem(color: .green, label: "Completed",
                                           value: "\(Int(completionRate * 100))%")
                                legendItem(color: .orange, label: "Pending",
                                           value: "\(Int((1 - completionRate) * 100))%")

                                Text("\(completed) done · \(pending) left")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(.tertiaryLabel))
                                    .padding(.top, 2)
                            }
                            Spacer()
                        }
                    }
                    .padding(16)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(16)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
            }
        }
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Sub-views

    @ViewBuilder
    func statCard(value: Int, label: String, bg: Color, textColor: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .tracking(0.8)
                .foregroundColor(textColor.opacity(0.7))
            Text("\(value)")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(textColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(bg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .tracking(1.0)
            .foregroundColor(Color(.secondaryLabel))
    }

    @ViewBuilder
    func legendItem(color: Color, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(Color(.label))
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(color)
        }
    }
}
